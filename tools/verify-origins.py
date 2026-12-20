#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
import argparse, importlib.util, json, pathlib, sys, tempfile
spec=importlib.util.spec_from_file_location('originlib',pathlib.Path(__file__).with_name('originlib.py'))
m=importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
p=argparse.ArgumentParser(description='Verify import coverage and hashes; --network also checks pinned upstream bytes.')
p.add_argument('--network',action='store_true'); p.add_argument('--write-tables',action='store_true')
p.add_argument('--project',action='append',help='Limit network fetches to named projects; offline checks still cover everything'); a=p.parse_args()
errors=[]; count=0
(m.ROOT/'.tmp').mkdir(exist_ok=True)
for folder,o in m.origins():
    try:
        for key in ('name','upstream_git','ref','commit','commit_date','license','imported','imports','excluded','patches','harnesses','license_files'):
            if key not in o: raise ValueError('missing key '+key)
        if not o['license_files']: raise ValueError('no licence file')
        if not o['commit'] and not (o.get('url') and len(o.get('sha256',''))==64): raise ValueError('neither commit nor hashed archive')
        manifest=json.loads((folder/'MANIFEST.json').read_text())
        mapped={x['local'] for x in o['imports']}
        if len(mapped)!=len(o['imports']): raise ValueError('duplicate destination mapping')
        if mapped!=set(manifest): raise ValueError('manifest/mapping coverage differs')
        allowed=mapped|m.META|set(o['patches'])|set(o.get('own_files',[]))
        for pth in folder.rglob('*'):
            if (pth.is_file() or pth.is_symlink()) and pth.relative_to(folder).as_posix() not in allowed:
                raise ValueError('uncovered file '+str(pth.relative_to(folder)))
        for rel in mapped:
            pth=m.safe(folder,rel)
            if not pth.exists() and not pth.is_symlink(): raise ValueError('missing '+rel)
            if ('symlink' if pth.is_symlink() else 'file')!=manifest[rel]['type']:raise ValueError('file type mismatch '+rel)
            if m.digest(pth)!=manifest[rel]['sha256']: raise ValueError('hash mismatch '+rel)
        for rel in o['license_files']+o['patches']:
            if not m.safe(folder,rel).is_file(): raise ValueError('missing licence/patch '+rel)
            if rel in o['license_files'] and rel not in mapped: raise ValueError('licence is not mapped upstream: '+rel)
        if a.network and (not a.project or o['name'] in a.project):
            with tempfile.TemporaryDirectory(dir=m.ROOT/'.tmp') as td:
                src,_=m.fetch(o,pathlib.Path(td))
                for item in o['imports']:
                    pth=m.safe(src,item['upstream']); local=m.safe(folder,item['local'])
                    if pth.is_symlink()!=local.is_symlink() or m.digest(pth)!=m.digest(local): raise ValueError('upstream differs '+item['local'])
        count+=len(mapped); print(o['name']+': OK ('+str(len(mapped))+' imported files)')
    except Exception as e: errors.append(folder.name+': '+str(e))
# A new project directory must not escape verification by omitting its origin.
for folder in m.ROOT.iterdir():
    if folder.is_dir() and folder.name not in {'.git','.tmp','tools','harness','golden','ci','results'} and not (folder/'ORIGIN.toml').is_file():
        errors.append(folder.name+': missing ORIGIN.toml')
golden=m.ROOT/'golden'
if golden.exists():
    import hashlib,tomllib
    folders=sorted(x for x in golden.iterdir() if x.is_dir())
    if folders:
        sys.path.insert(0,str(m.ROOT/'harness'))
        from fingerprints import fingerprint
        from adapters import cases as adapter_cases
        from upstream_fixtures import cases as fixture_cases
        import more_suites as more, python
        def golden_cases(suite):
            if suite in python.PROJECTS:return python.cases(suite)
            if suite=="hush-ported":return fixture_cases()
            if suite=="onetrue-awk-bugs-fixed":return __import__("awk_bugs").cases()
            if suite in more.REFS:return more.cases(suite)
            return adapter_cases(suite)
    for folder in folders:
        # CPython 3.13 sources (cpython-language, cpython-libtest) parse only with Python 3.13 or later
        if folder.name in python.PROJECTS and folder.name!=python.PROGRAMS and sys.version_info<(3,13):
            print('golden/'+folder.name+': skipped, regenerating its cases needs Python 3.13 or later');continue
        try:
            op=folder/'ORIGIN.toml'
            if not op.exists():raise ValueError('missing generated ORIGIN.toml')
            go=tomllib.loads(op.read_text())
            if go['cases_sha256']!=fingerprint(folder.name,golden_cases(folder.name)):raise ValueError('stale generated inputs/adapters')
            observed=folder/go['observations']
            header=json.loads(observed.open().readline())
            if header['cases_sha256']!=go['cases_sha256']:raise ValueError('recorded case fingerprint differs from generated origin')
            for name,sha in go['coverage']['sha256'].items():
                if hashlib.sha256((folder/name).read_bytes()).hexdigest()!=sha:raise ValueError('generated file hash mismatch '+name)
            if hashlib.sha256(observed.read_bytes()).hexdigest()!=go['observations_sha256']:raise ValueError('observation hash mismatch')
            allowed=set(go['coverage']['files'])
            for f in folder.rglob('*'):
                if f.is_file() and f.relative_to(folder).as_posix() not in allowed:raise ValueError('uncovered generated file '+str(f))
            for item in go.get('inputs',[]):
                project=m.ROOT/item['project']
                if hashlib.sha256((project/'MANIFEST.json').read_bytes()).hexdigest()!=item['manifest_sha256']:raise ValueError('generated input changed '+item['project'])
        except Exception as e:errors.append('golden/'+folder.name+': '+str(e))
for name,body in m.tables().items():
    path=m.ROOT/name
    if a.write_tables: path.write_text(body)
    elif not path.exists() or path.read_text()!=body: errors.append(name+': stale; regenerate tables')
for error in errors: print(error,file=sys.stderr)
print(json.dumps({'projects':len(m.origins()),'files':count,'errors':len(errors),'network':a.network}))
sys.exit(bool(errors))
