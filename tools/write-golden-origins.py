#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Record derivation metadata after generating observations; never alter observations."""
import argparse,hashlib,json,pathlib,subprocess,sys,tomllib
ROOT=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'harness'))
from fingerprints import PROJECTS,fingerprint
from adapters import cases as adapter_cases
from upstream_fixtures import cases as fixture_cases
import more_suites as more, python
PROJECTS=dict(PROJECTS,**more.PROJECTS)
def cases(suite):
    if suite in python.PROJECTS:return python.cases(suite)
    if suite=="hush-ported":return fixture_cases()
    if suite=="onetrue-awk-bugs-fixed":return __import__("awk_bugs").cases()
    if suite in more.REFS:return more.cases(suite)
    return adapter_cases(suite)
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--suite',choices=[p.parent.name for p in (ROOT/'golden').glob('*/observations.jsonl')])
selected=parser.parse_args().suite
q=json.dumps
for path in sorted((ROOT/'golden').glob('*/observations.jsonl')):
 suite=path.parent.name
 if selected and suite!=selected:continue
 header=json.loads(path.open().readline());projects=PROJECTS.get(suite,[])
 if header['cases_sha256']!=fingerprint(suite,cases(suite)):raise SystemExit(suite+': stale observations; re-record before writing provenance')
 if suite=='nu-table':subprocess.run([sys.executable,'-I',str(ROOT/'tools/emit-nu-table-legacy.py')],check=True)
 lines=['# SPDX-License-Identifier: MIT','kind = "generated-reference-observations"','name = '+q(suite),'generator = '+q('python3 -I harness/run.py --record --suite '+suite),'reference_versions = "golden/REFERENCE-VERSIONS.toml"','imported = '+q(__import__('datetime').date.today().isoformat()),'observations = "observations.jsonl"','observations_sha256 = '+q(hashlib.sha256(path.read_bytes()).hexdigest()),'cases_sha256 = '+q(header['cases_sha256']),'input_projects = '+q(projects),'notes = "Generated observations retain upstream diagnostics and fixture expectations; no blanket MIT licence is asserted for copied output text. Keep this data in the test-only repository."']
 for name in projects:
  origin=ROOT/name/'ORIGIN.toml';o=tomllib.loads(origin.read_text())
  lines+=['','[[inputs]]','project = '+q(name),'origin = '+q(name+'/ORIGIN.toml'),'license = '+q(o['license']),'manifest_sha256 = '+q(hashlib.sha256((origin.parent/'MANIFEST.json').read_bytes()).hexdigest())]
 own_files=['observations.jsonl','ORIGIN.toml']
 if suite=='posix':own_files+=['manifest.jsonl','contested-ids.json']
 if suite=='nu-table':own_files+=['nu-expected.txt']
 lines+=['','covered_files = '+q(own_files)] if not projects else []
 # Put coverage in its own table so it does not accidentally become part of the last [[inputs]] record.
 lines+=['','[coverage]','files = '+q(own_files),'','[coverage.sha256]']
 for name in own_files:
  if name!='ORIGIN.toml':lines.append(q(name)+' = '+q(hashlib.sha256((path.parent/name).read_bytes()).hexdigest()))
 (path.parent/'ORIGIN.toml').write_text('\n'.join(lines)+'\n')
print('Recorded golden derivation metadata')
