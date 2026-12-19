#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Fail on new gaps, changed error classes, missing suites or harness errors."""
import argparse,json,pathlib,sys
ROOT=pathlib.Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--summary',required=True);p.add_argument('--baseline',default=str(ROOT/'golden/BASELINE.json'));a=p.parse_args()
path=pathlib.Path(a.summary);base=json.loads(pathlib.Path(a.baseline).read_text())['suites'];reports=list(map(json.loads,path.read_text().splitlines()))
rows={r['suite']:r for r in reports}
errors=[];improvements=0
if len(rows)!=len(reports):errors.append('duplicate suite in summary')
if set(rows)!=set(base):errors.append('suite set differs: missing='+str(sorted(set(base)-set(rows)))+' extra='+str(sorted(set(rows)-set(base))))
for suite,r in rows.items():
 if suite not in base:continue
 expected=base[suite]
 if r.get('mode') not in ('golden','live'):
  errors.append(suite+': target was not tested');continue
 if r['total']<=0 or r['pass']+r['fail']!=r['total']:errors.append(suite+': inconsistent or empty summary')
 if r['harness_errors'] or r['skipped']:errors.append(suite+': incomplete/harness error')
 if r['total']!=expected['total']:errors.append(suite+': case count changed; review selection and baseline')
 details=path.parent/(suite+'.details.jsonl');actual={}
 if not details.exists():errors.append(suite+': missing details');continue
 for d in map(json.loads,details.read_text().splitlines()):
  if 'error' in d:errors.append(suite+': '+d['error']);continue
  o=d.get('dialectsh',{});ref=d.get('reference',{})
  actual[d['id']]='reference-timeout' if ref.get('timeout') else ('timeout' if o.get('timeout') else o.get('class','difference'))
 if len(actual)!=r['fail']:errors.append(suite+': failure count/details disagree')
 for id,kind in actual.items():
  e=expected['failures'].get(id)
  if kind not in (e if isinstance(e,list) else [e]):errors.append(suite+'/'+id+': new or changed failure '+kind)
 improvements+=len(set(expected['failures'])-set(actual))
for e in errors:print(e,file=sys.stderr)
print(json.dumps({'regressions':len(errors),'improvements':improvements,'suites':len(rows)}))
sys.exit(bool(errors))
