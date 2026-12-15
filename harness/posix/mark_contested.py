#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Mark cases that fail on ALL reference shells (dash, busybox ash, mksh) as contested.

  python3 -I tests/posix/mark_contested.py [--ref-dir tests/posix/ref] [--manifest ...]

Reads <ref-dir>/{dash,ash,mksh}.tsv (written by ref.sh, a run BEFORE marking so all
non-excluded cases were run) and sets contested=true on cases failing in every one.
Idempotent: existing contested flags are recomputed from the TSVs.
"""
import argparse, csv, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser()
ap.add_argument('--ref-dir', default=os.path.join(HERE, 'ref'))
ap.add_argument('--manifest', default=os.path.join(HERE, 'manifest.jsonl'))
a = ap.parse_args()

res = {}
for sh in ('dash', 'ash', 'mksh'):
    with open(os.path.join(a.ref_dir, sh + '.tsv'), encoding='utf-8', newline='') as f:
        for row in csv.DictReader(f, delimiter='\t', quoting=csv.QUOTE_NONE):
            res.setdefault(row['id'], {})[sh] = row['result']
recs = [json.loads(l) for l in open(a.manifest, encoding='utf-8')]
n = 0
for r in recs:
    got = res.get(r['id'])
    r['contested'] = bool(not r['excluded'] and got and len(got) == 3 and all(v != 'PASS' for v in got.values()))
    n += r['contested']
with open(a.manifest, 'w', encoding='utf-8', newline='\n') as f:
    for r in recs:
        f.write(json.dumps(r, ensure_ascii=True, sort_keys=True) + '\n')
from collections import Counter
c = Counter(r['suite'] for r in recs if r['contested'])
print('contested: %d  %s' % (n, dict(c)))
