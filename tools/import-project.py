#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Import only reviewed upstream paths, preserving bytes and recording file-level mappings."""
import argparse,datetime,importlib.util,json,pathlib,shutil,tempfile
spec=importlib.util.spec_from_file_location('originlib',pathlib.Path(__file__).with_name('originlib.py'));m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
p=argparse.ArgumentParser();p.add_argument('name');p.add_argument('upstream_git');p.add_argument('ref');p.add_argument('--path',action='append',required=True,help='UPSTREAM or UPSTREAM:LOCAL');p.add_argument('--license',required=True);p.add_argument('--license-path',action='append',required=True);p.add_argument('--harness',action='append',default=[]);p.add_argument('--tarball');p.add_argument('--sha256');a=p.parse_args()
if '/' in a.name or a.name.startswith('.'):p.error('name must be a plain project directory')
out=m.safe(m.ROOT,a.name)
if out.exists():p.error('project exists; use update.py and review the explicit selection')
selection=[]
for value in a.path:
 src,sep,dst=value.partition(':');selection.append({'upstream':src,'local':dst if sep else src});m.safe(m.ROOT,src);m.safe(m.ROOT,dst if sep else src)
for rel in a.license_path:
 m.safe(m.ROOT,rel)
 if not any(x['upstream']==rel or rel.startswith(x['upstream'].rstrip('/')+'/') for x in selection):selection.append({'upstream':rel,'local':rel})
o={'name':a.name,'upstream_git':a.upstream_git,'url':a.tarball or '', 'sha256':a.sha256 or '', 'ref':a.ref,'commit':a.ref if not a.tarball else '', 'commit_date':'','license':a.license,'imported':datetime.date.today().isoformat(),'license_files':a.license_path,'excluded':['All upstream files not covered by the explicit import mappings are outside this reviewed selection.'],'patches':[],'harnesses':a.harness,'notes':'Imported independently with tools/import-project.py; no upstream file edited.','imports':selection}
if a.tarball and not a.sha256:p.error('--tarball requires --sha256')
(m.ROOT/'.tmp').mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(dir=m.ROOT/'.tmp') as td:
 tree,new=m.fetch(o,pathlib.Path(td));stage=pathlib.Path(td)/'stage';stage.mkdir();imports=[]
 for item in selection:
  source=m.safe(tree,item['upstream'])
  if not source.exists() and not source.is_symlink():raise SystemExit('missing upstream path '+item['upstream'])
  files=[source] if source.is_file() or source.is_symlink() else [x for x in source.rglob('*') if x.is_file() or x.is_symlink()]
  for src in files:
   rel=item['local'] if src==source else (pathlib.PurePosixPath(item['local'])/src.relative_to(source)).as_posix();dst=m.safe(stage,rel);dst.parent.mkdir(parents=True,exist_ok=True)
   if dst.exists() or dst.is_symlink():continue
   if src.is_symlink():dst.symlink_to(src.readlink())
   else:shutil.copy2(src,dst)
   imports.append({'upstream':src.relative_to(tree).as_posix(),'local':rel})
 new['imports']=sorted(imports,key=lambda x:x['local'])
 # Licence paths may be relocated by a mapping; record their actual destinations.
 new['license_files']=[next(x['local'] for x in imports if x['upstream']==rel) for rel in a.license_path]
 (stage/'ORIGIN.toml').write_text(m.dump(new))
 (stage/'MANIFEST.json').write_text(json.dumps({x['local']:{'sha256':m.digest(stage/x['local']),'type':'symlink' if (stage/x['local']).is_symlink() else 'file','target':str((stage/x['local']).readlink()) if (stage/x['local']).is_symlink() else ''} for x in imports},indent=2,sort_keys=True)+'\n')
 shutil.move(stage,out)
for name,body in m.tables().items():(m.ROOT/name).write_text(body)
print('Imported '+a.name+': '+str(len(imports))+' files; run verify-origins.py --network and review git diff before committing.')
