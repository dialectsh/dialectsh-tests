#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
import argparse,concurrent.futures,hashlib,json,os,pathlib,shutil,sys,tempfile,tomllib
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from common import ROOT,TMP,run,prepare_links
from adapters import REFS,cases,execute,reference
from fingerprints import fingerprint
import upstream_fixtures as fixture
import real_make
import more_suites as more
import awk_bugs
import python
# Suites judged by expectations shipped with the upstream fixtures; they need no reference program.
FIXTURES={'hush-ported':fixture,'onetrue-awk-bugs-fixed':awk_bugs}
# Keep historical adapters byte-identical: their goldens bind to adapters.py.
legacy_cases,legacy_execute,legacy_reference=cases,execute,reference
REFS=dict(REFS,**more.REFS)
def cases(suite):
    if suite in python.PROJECTS:return python.cases(suite)
    return more.cases(suite) if suite in more.REFS else legacy_cases(suite)
def execute(suite,c,exe,work,is_dsh):
    if suite in python.PROJECTS:return python.execute(suite,c,exe,work,is_dsh)
    return more.execute(suite,c,exe,work,is_dsh) if suite in more.REFS else legacy_execute(suite,c,exe,work,is_dsh)
def reference(suite):
    if suite in python.PROJECTS:return python.reference()
    return more.reference(suite) if suite in more.REFS else legacy_reference(suite)
DEFAULT=list(REFS)+list(FIXTURES)
# The experimental Python frontend is absent from release builds and the public export.
REFS.update({s: ('CPYTHON_REF','python3.13') for s in python.PROJECTS})
AVAILABLE=DEFAULT+list(python.PROJECTS)
sys.setrecursionlimit(10000)
p=argparse.ArgumentParser(description='Offline and live dialectsh compatibility verification')
p.add_argument('--dsh',help='the dialectsh binary, or the build directory that holds it (proto/build); required except with --list and --record');p.add_argument('--suite',action='append',choices=AVAILABLE)
g=p.add_mutually_exclusive_group();g.add_argument('--golden',action='store_true');g.add_argument('--live',action='store_true')
p.add_argument('--record',action='store_true',help='Generate golden observations from references; does not execute dialectsh')
p.add_argument('--jobs',type=int,default=4);p.add_argument('--summary',default=str(ROOT/'results/summary.jsonl'));p.add_argument('--list',action='store_true')
p.add_argument('--dsh-lib',help='Runtime lib directory for a development binary; copied into ignored scratch')
p.add_argument('--dsh-lua',help='Companion appubox-lua directory if not beside the original proto/lib tree')
a=p.parse_args();selected=a.suite or DEFAULT
if a.dsh_lib:
    try:more.RUNTIME=more.stage_runtime(a.dsh_lib,a.dsh_lua)
    except ValueError as e:p.error(str(e))
if a.list:
    for s in selected: print(f'{s}: {len(FIXTURES[s].cases() if s in FIXTURES else cases(s))} cases; reference {REFS[s][1] if s in REFS else "retained upstream expectations"}')
    sys.exit(0)
if not a.record and not a.dsh:p.error('--dsh is required: the dialectsh binary or its build directory')
dsh=pathlib.Path(a.dsh or '.').resolve()
if dsh.is_dir():dsh=dsh/'dialectsh'
if not a.record and not dsh.is_file():p.error('dialectsh binary does not exist: '+str(dsh))
if a.jobs<1:p.error('--jobs must be positive')
def canonical_version(text):
    import re
    m=re.search(r'(?<![0-9])[0-9]+\.[0-9]+(?:\.[0-9]+)?',text)
    return m.group(0) if m else text
summary=pathlib.Path(a.summary);summary.parent.mkdir(parents=True,exist_ok=True)
versions={};error=False
# argv[0] chooses a frontend; create links in this repository's ignored temporary directory.
links=prepare_links(dsh) if not a.record else TMP/'frontends'
with summary.open('w') as stream:
 for suite in selected:
    cs=FIXTURES[suite].cases() if suite in FIXTURES else cases(suite);gp=ROOT/'golden'/suite/'observations.jsonl';ref=None if suite in FIXTURES else reference(suite)
    front={'bash-cases':'bash','make-cases':'make','just-features':'just','nu-diff':'nu','nu-cases':'nu','nu-conformance':'nu','jq':'jq','posix':'sh','zsh-ztst':'zsh','make-upstream':'make','bash-upstream':'bash','busybox-ash':'sh','gawk-programs':'sh','toybox':'sh','bats-core':'bash','ninja-cases':'ninja','task-cases':'task','zsh-cases':'zsh','make-real':'make','ninja-real':'ninja','nu-table':'nu','hush-ported':'dialectsh'}.get(suite,'dialectsh')
    row={'suite':suite,'mode':'record' if a.record else ('live' if a.live else 'golden'),'total':len(cs),'pass':0,'fail':0,'skipped':0,'harness_errors':0,'timeouts':0,'reference_pass':0,'matches_reference':0,'assertions_pass':0,'assertions_total':0,'reference_assertions_pass':0}
    if not cs:
        row['harness_errors']=1;row['reason']='empty suite'
    elif (a.record or a.live) and not ref and suite not in FIXTURES:
        row.update(skipped=len(cs),harness_errors=1,reason='missing reference '+REFS[suite][1])
    elif not (a.record or a.live) and not gp.is_file():
        row.update(skipped=len(cs),harness_errors=1,reason='no recorded golden observations')
    else:
        source_hash=fingerprint(suite,cs)
        stored={}
        if not (a.record or a.live):
            lines=gp.read_text().splitlines();header=json.loads(lines[0])
            if header.get('cases_sha256')!=source_hash:raise SystemExit(suite+': golden cases changed; re-record')
            stored={r['id']:r['result'] for r in map(json.loads,lines[1:])}
            if set(stored)!={c['id'] for c in cs}:raise SystemExit(suite+': golden case ids differ')
        if (a.record or a.live) and suite in FIXTURES:
            versions[suite]={'tool':'upstream fixture expectations','version':{'hush-ported':'Hush 560c33a2dc8bf967b4fb0c80e3f18ca8934615ff + owner translation patch','onetrue-awk-bugs-fixed':'onetrue-awk 72e9b56caddb4a6f8d1405315a5183c26b8650a4 bugs-fixed/*.ok, *.ok2'}[suite],'recorded':__import__('datetime').date.today().isoformat()}
        elif a.record or a.live:
            try:
                with tempfile.TemporaryDirectory(dir=TMP) as vd:
                    v=run([ref,'--version'],vd)
                    if v['rc'] or v['timeout']:raise RuntimeError('reference --version failed')
                    version=v['stdout'].decode(errors='replace').splitlines()
                    if not version:raise RuntimeError('reference --version returned no version')
                    versions[suite]={'tool':REFS[suite][1],'version':version[0], 'binary_sha256':hashlib.sha256(pathlib.Path(ref).read_bytes()).hexdigest(),'recorded':__import__('datetime').date.today().isoformat()}
                if suite in python.PROJECTS and version[0]!='Python 3.13.18':
                    raise RuntimeError(suite+' requires CPython 3.13.18')
                if a.live:
                    vp=ROOT/'golden/REFERENCE-VERSIONS.toml'
                    locked=tomllib.loads(vp.read_text()).get('references',{}).get(suite,{}) if vp.exists() else {}
                    if canonical_version(versions[suite]['version'])!=canonical_version(locked.get('version','')):
                        row.update(skipped=len(cs),harness_errors=1,reason='reference version differs from recording: '+versions[suite]['version'])
            except Exception as e:row.update(skipped=len(cs),harness_errors=1,reason=str(e))
        if not row['harness_errors']:
            def one(pair):
                i,c=pair
                with tempfile.TemporaryDirectory(prefix=suite+'-',dir=TMP) as td:
                    work=pathlib.Path(td)/'work'
                    try:
                        r=(FIXTURES[suite].reference(c) if suite in FIXTURES else real_make.execute(c,ref,work) if suite=='make-real' else execute(suite,c,ref,work,False)) if a.record or a.live else stored[c['id']]
                        o=None if a.record else (FIXTURES[suite].execute(c,links/front,work) if suite in FIXTURES else real_make.execute(c,links/front,work) if suite=='make-real' else execute(suite,c,links/front,work,True))
                        return c['id'],r,o,None
                    except Exception as e:return c['id'],{},None,type(e).__name__+': '+str(e)
            with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:res=list(ex.map(one,enumerate(cs)))
            details=[];records=[]
            for id,r,o,e in res:
                if e:
                    row['harness_errors']+=1;details.append({'id':id,'error':e});continue
                row['reference_pass']+=bool(r.get('oracle_pass',not r.get('timeout') and r.get('rc',0)==0))
                row['reference_assertions_pass']+=r.get('assertions_pass',0)
                row['assertions_total']+=r.get('assertions_total',0)
                row['assertions_pass']+=(r if a.record else o).get('assertions_pass',0)
                if a.record:
                    records.append({'id':id,'result':r});row['pass']+=not r.get('timeout');row['fail']+=bool(r.get('timeout'));row['timeouts']+=bool(r.get('timeout'));continue
                same=o==r
                # The upstream oracle must pass even if the reference fails in the same way.
                ok=o.get('oracle_pass',same) and not o.get('timeout') and not r.get('timeout')
                if suite in more.REFS:
                    ok=ok and not o.get('limited') and not r.get('limited')
                    row['resource_limited']=row.get('resource_limited',0)+bool(o.get('limited') or r.get('limited'))
                    row['assertions_total']+=o.get('assertions_total',0)-r.get('assertions_total',0)
                    row['assertions_skipped']=row.get('assertions_skipped',0)+o.get('assertions_skipped',0)
                row['matches_reference']+=same;row['pass']+=bool(ok);row['fail']+=not ok;row['timeouts']+=bool(o.get('timeout') or r.get('timeout'))
                if not ok:details.append({'id':id,'reference':r,'dialectsh':o})
            if a.record and not row['harness_errors']:
                gp.parent.mkdir(parents=True,exist_ok=True)
                stage=gp.with_name('observations.'+str(os.getpid())+'.tmp')
                with stage.open('w') as out:
                    out.write(json.dumps({'format':1,'suite':suite,'cases_sha256':source_hash,'reference':versions[suite]},sort_keys=True)+'\n')
                    for r in records:out.write(json.dumps(r,sort_keys=True)+'\n')
                os.replace(stage,gp)
            dp=summary.parent/(suite+'.details.jsonl')
            with dp.open('w') as out:
                for d in details:out.write(json.dumps(d,sort_keys=True)+'\n')
    if a.record and suite in python.PROJECTS and row['harness_errors']:
        versions.pop(suite,None)
    stream.write(json.dumps(row,sort_keys=True)+'\n');stream.flush()
    print(json.dumps(row,sort_keys=True),flush=True)
    print(f'{suite}: {row["pass"]}/{row["total"]} pass, {row["fail"]} fail, {row["skipped"]} skipped, {row["harness_errors"]} harness errors',file=sys.stderr,flush=True)
    error |= bool(row['fail'] or row['harness_errors'] or row['skipped'])
if a.record and versions:
    vp=ROOT/'golden/REFERENCE-VERSIONS.toml';old=tomllib.loads(vp.read_text()).get('references',{}) if vp.exists() else {};old.update(versions)
    with vp.open('w') as out:
        out.write('# SPDX-License-Identifier: MIT\n# Exact output from reference --version; executable SHA256 identifies this host build.\n')
        for s,v in sorted(old.items()):
            out.write('\n[references.'+json.dumps(s)+']\n')
            for k,val in v.items():out.write(k+' = '+json.dumps(val)+'\n')
        dependencies=ROOT/'golden/DEPENDENCIES.toml'
        if dependencies.exists():out.write('\n'+dependencies.read_text())
sys.exit(bool(error))
