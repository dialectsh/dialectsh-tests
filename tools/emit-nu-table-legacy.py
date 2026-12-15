#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Build the legacy table-store oracle file from the pinned nu observations."""
import base64,json,pathlib,sys
ROOT=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'harness'))
from adapters import cases
path=ROOT/'golden/nu-table/observations.jsonl'
rows={r['id']:r['result'] for r in map(json.loads,path.read_text().splitlines()[1:])}
with (path.parent/'nu-expected.txt').open('w') as out:
 for c in cases('nu-table'):
  r=rows[c['id']]
  if r['timeout']:raise SystemExit('reference timed out')
  raw=base64.b64decode(r['stdout'])+base64.b64decode(r['stderr'])
  out.write('== '+c['src']+'\n');lines=raw.decode('utf-8','replace').splitlines()[:40]
  if lines:out.write('\n'.join(lines)+'\n')
print('Materialized the legacy table oracle from recorded Nu output')
