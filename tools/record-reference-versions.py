#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Inspect pinned reference identities without running suites or changing observations."""
import argparse,hashlib,json,pathlib,sys,tempfile,tomllib
ROOT=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'harness'))
from common import run,TMP
from adapters import REFS,reference
import more_suites as more
legacy_reference=reference
REFS=dict(REFS,**more.REFS)
def reference(suite):return more.reference(suite) if suite in more.REFS else legacy_reference(suite)
p=argparse.ArgumentParser();p.add_argument('--suite',action='append',choices=list(REFS));a=p.parse_args()
path=ROOT/'golden/REFERENCE-VERSIONS.toml';old=tomllib.loads(path.read_text()).get('references',{}) if path.exists() else {}
for suite in a.suite or REFS:
 exe=reference(suite)
 if not exe:raise SystemExit(suite+': missing reference')
 with tempfile.TemporaryDirectory(dir=TMP) as d:r=run([exe,'--version'],d)
 if r['rc'] or r['timeout'] or not r['stdout']:raise SystemExit(suite+': version inspection failed')
 old[suite]={'tool':REFS[suite][1],'version':r['stdout'].decode(errors='replace').splitlines()[0],'binary_sha256':hashlib.sha256(pathlib.Path(exe).read_bytes()).hexdigest(),'recorded':__import__('datetime').date.today().isoformat()}
with path.open('w') as f:
 f.write('# SPDX-License-Identifier: MIT\n')
 for suite,item in sorted(old.items()):
  f.write('\n[references.'+json.dumps(suite)+']\n')
  for key,val in item.items():f.write(key+' = '+json.dumps(val)+'\n')
 dependencies=ROOT/'golden/DEPENDENCIES.toml'
 if dependencies.exists():f.write('\n'+dependencies.read_text())
print('Recorded reference identities for '+str(len(old))+' suites')
