#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Update a project's explicit import selection. Never execute upstream build scripts."""
import argparse,datetime,importlib.util,json,pathlib,shutil,subprocess,tempfile,tomllib
spec=importlib.util.spec_from_file_location('originlib',pathlib.Path(__file__).with_name('originlib.py'))
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
p=argparse.ArgumentParser();p.add_argument('project');p.add_argument('new_ref');a=p.parse_args()
folder=m.safe(m.ROOT,a.project)
o=tomllib.loads((folder/'ORIGIN.toml').read_text())
(m.ROOT/'.tmp').mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(dir=m.ROOT/'.tmp') as td:
    tree,new=m.fetch(o,pathlib.Path(td),a.new_ref)
    # Validate all sources before making any change. Renames and new cases require reviewed mapping edits.
    for item in o['imports']:
        src=m.safe(tree,item['upstream'])
        if not src.is_file() and not src.is_symlink(): raise SystemExit('mapped file disappeared: '+item['upstream'])
    for patch in o['patches']:
        checked=subprocess.run(['patch','--batch','--dry-run','-p1','-i',str(folder/patch)],cwd=tree,capture_output=True)
        if checked.returncode:
            raise SystemExit('patch does not apply; rebase before updating: '+patch+'\n'+checked.stderr.decode(errors='replace'))
    for item in o['imports']:
        src=m.safe(tree,item['upstream']);dst=m.safe(folder,item['local']);dst.parent.mkdir(parents=True,exist_ok=True)
        if dst.is_symlink():dst.unlink()
        if src.is_symlink():dst.symlink_to(src.readlink())
        else:shutil.copy2(src,dst)
    new['imported']=datetime.date.today().isoformat()
    (folder/'ORIGIN.toml').write_text(m.dump(new))
    man={i['local']:{'sha256':m.digest(folder/i['local']),'type':'symlink' if (folder/i['local']).is_symlink() else 'file','target':str((folder/i['local']).readlink()) if (folder/i['local']).is_symlink() else ''} for i in new['imports']}
    (folder/'MANIFEST.json').write_text(json.dumps(man,indent=2,sort_keys=True)+'\n')
for name,body in m.tables().items():(m.ROOT/name).write_text(body)
print('Updated '+a.project+' to '+new['commit']+'; review git diff, regenerate golden outputs, and run origin verification.')
