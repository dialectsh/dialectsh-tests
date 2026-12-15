#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Record host tools that can affect a reference run; no suite code is executed."""
import hashlib,json,pathlib,shutil,sys,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'harness'))
from common import run,TMP
commands={'coreutils':['sort','--version'],'grep':['grep','--version'],'sed':['sed','--version'],'findutils':['find','--version'],'tar':['tar','--version'],'gzip':['gzip','--version'],'gawk':['gawk','--version'],'cmake':['cmake','--version'],'cc':['cc','--version'],'bison':['bison','--version'],'perl':['perl','-e','printf("%vd\\n", $^V)'],'python3':['python3','--version'],'bubblewrap':['bwrap','--version'],'patch':['patch','--version'],'busybox':['busybox','--help'],'parallel':['parallel','--version']}
lines=['# SPDX-License-Identifier: MIT','# Host identities used to produce the golden observations; reference release archives are pinned in ci/reference-sources.toml.']
with tempfile.TemporaryDirectory(dir=TMP) as d:
 for name,argv in commands.items():
  exe=shutil.which(argv[0])
  if not exe:raise SystemExit('missing dependency '+name)
  r=run([exe]+argv[1:],d)
  if r['timeout'] or r['rc']:raise SystemExit('cannot inspect '+name)
  version=(r['stdout'] or r['stderr']).decode(errors='replace').splitlines()[0]
  lines+=['','[dependencies.'+json.dumps(name)+']','version = '+json.dumps(version),'binary_sha256 = '+json.dumps(hashlib.sha256(pathlib.Path(exe).read_bytes()).hexdigest())]
body='\n'.join(lines)+'\n';(ROOT/'golden/DEPENDENCIES.toml').write_text(body)
# Preserve references while refreshing only the dependency section in the aggregate record.
vp=ROOT/'golden/REFERENCE-VERSIONS.toml'
if vp.exists():
 text=vp.read_text().split('\n# Host identities used to produce the golden observations;')[0]
 # Strip a prior appended dependency block, including its SPDX line.
 i=text.find('\n[dependencies.')
 if i>=0:text=text[:i]
 vp.write_text(text.rstrip()+'\n\n'+body)
print('Recorded '+str(len(commands))+' host dependencies')
