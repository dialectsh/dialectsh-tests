#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Compare a supplied tar executable against the committed GNU tar observations."""
import argparse, concurrent.futures, json, pathlib, shutil, sys, tempfile
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]/'harness'))
import more_suites as m
from fingerprints import fingerprint

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--tar',required=True,help='Executable to invoke through an argv[0] tar link')
p.add_argument('--dsh-lib',help='Optional copied development runtime for dialectsh')
p.add_argument('--dsh-lua',help='Companion Lua directory if not beside proto/lib')
p.add_argument('--suite',action='append',choices=['tar-go','tar-cpython','tar-libarchive','tar-busybox'])
p.add_argument('--jobs',type=int,default=4)
p.add_argument('--summary',default=str(m.ROOT/'results/tar-corpus/summary.jsonl'))
a=p.parse_args(); binary=pathlib.Path(a.tar).resolve()
if not binary.is_file() or a.jobs<1:p.error('executable must exist and jobs must be positive')
if a.dsh_lib:
    try:m.RUNTIME=m.stage_runtime(a.dsh_lib,a.dsh_lua)
    except ValueError as e:p.error(str(e))
summary=pathlib.Path(a.summary);summary.parent.mkdir(parents=True,exist_ok=True);failed=False
with tempfile.TemporaryDirectory(prefix='tar-corpus-',dir=m.TMP) as td, summary.open('w') as stream:
    staging=pathlib.Path(td); target=staging/'tar';shutil.copy2(binary,target)
    for suite in a.suite or ['tar-go','tar-cpython','tar-libarchive','tar-busybox']:
        cases=m.cases(suite);lines=(m.ROOT/'golden'/suite/'observations.jsonl').read_text().splitlines();header=json.loads(lines[0])
        if header['cases_sha256']!=fingerprint(suite,cases):raise SystemExit(suite+': stale expected data')
        expected={r['id']:r['result'] for r in map(json.loads,lines[1:])}
        if set(expected)!={c['id'] for c in cases}:raise SystemExit(suite+': expected case IDs differ')
        def one(c):
            try:
                with tempfile.TemporaryDirectory(prefix=suite+'-',dir=m.TMP) as td:
                    result=m.execute(suite,c,target,pathlib.Path(td)/'work',True)
                ref=expected[c['id']];ok=result==ref and not result['timeout'] and not ref['timeout'] and not result['limited'] and not ref['limited']
                return {'id':c['id'],'pass':ok,'reference':ref,'actual':result}
            except Exception as e:return {'id':c['id'],'pass':False,'error':str(e)}
        with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:results=list(ex.map(one,cases))
        row={'suite':suite,'total':len(results),'pass':sum(r['pass'] for r in results),'fail':sum(not r['pass'] for r in results),'harness_errors':sum('error' in r for r in results)}
        with (summary.parent/(suite+'.details.jsonl')).open('w') as out:
            for r in results:
                if not r['pass']:out.write(json.dumps(r,sort_keys=True)+'\n')
        stream.write(json.dumps(row,sort_keys=True)+'\n');print(json.dumps(row,sort_keys=True),flush=True);failed|=bool(row['fail'])
sys.exit(failed)
