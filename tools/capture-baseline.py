#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Capture known gaps without changing any pass/fail count or reference observation."""
import argparse,hashlib,json,pathlib
ROOT=pathlib.Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--summary',required=True);p.add_argument('--binary',required=True)
p.add_argument('--output',type=pathlib.Path,default=ROOT/'golden/BASELINE.json')
a=p.parse_args()
summary=pathlib.Path(a.summary);rows=[json.loads(l) for l in summary.read_text().splitlines()]
result={'recorded':__import__('datetime').date.today().isoformat(),'dialectsh_sha256':hashlib.sha256(pathlib.Path(a.binary).read_bytes()).hexdigest(),'suites':{}}
if not rows or len({r['suite'] for r in rows})!=len(rows):raise SystemExit('empty or duplicate suite selection')
for r in rows:
 if r.get('mode') not in ('golden','live'):raise SystemExit('target was not tested: '+r['suite'])
 if r['total']<=0 or r['pass']+r['fail']!=r['total']:raise SystemExit('inconsistent or empty summary: '+r['suite'])
 if r['harness_errors'] or r['skipped']:raise SystemExit('refusing baseline with incomplete suite '+r['suite'])
 details=summary.parent/(r['suite']+'.details.jsonl');fails={}
 for d in map(json.loads,details.read_text().splitlines()):
  if 'error' in d:raise SystemExit('refusing baseline with harness error')
  o=d.get('dialectsh',{});ref=d.get('reference',{})
  kind='reference-timeout' if ref.get('timeout') else ('timeout' if o.get('timeout') else o.get('class','difference'))
  fails[d['id']]=kind
 if len(fails)!=r['fail']:raise SystemExit('failure details/count differ: '+r['suite'])
 result['suites'][r['suite']]={'total':r['total'],'failures':fails}
a.output.write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
print('Recorded existing gaps for '+str(len(rows))+' suites; raw counts unchanged')
