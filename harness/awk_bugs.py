# SPDX-License-Identifier: MIT
"""onetrue-awk bugs-fixed/: each NAME.awk runs as `awk -f NAME.awk [NAME.in]` with stderr merged into stdout, and
passes when the output equals NAME.ok or NAME.ok2, as upstream's bugs-fixed/REGRESS judges it. Upstream runs its
own build as ../a.out, so that program name in the expectations stands for the awk under test (`awk`)."""
import os,pathlib,shutil
from common import ROOT,clean,run
PROJECT='onetrue-awk'
SRC=ROOT/'onetrue-awk/bugs-fixed'
def expected(stem):
    out=[]
    for ext in ('.ok','.ok2'):
        f=SRC/(stem+ext)
        if f.is_file():out.append(f.read_bytes().replace(b'../a.out',b'awk').decode('utf-8','surrogateescape'))
    return out
def cases():
    return [{'id':p.stem,'path':str(p.relative_to(ROOT))} for p in sorted(SRC.glob('*.awk'))]
def reference(c):
    return {'expected':expected(c['id']),'timeout':False,'oracle_pass':True}
def execute(c,exe,work):
    clean(work);shutil.rmtree(work);shutil.copytree(SRC,work)
    # the awk applet under the name upstream's messages use; a hard link keeps argv[0] and the binary
    bindir=work.parent/'bin';bindir.mkdir(exist_ok=True);awk=bindir/'awk'
    if not awk.exists():os.link(pathlib.Path(exe).resolve(),awk)
    stem=c['id'];args=[str(awk),'-f',stem+'.awk']+([stem+'.in'] if (work/(stem+'.in')).is_file() else [])
    p=run(['/usr/bin/bash','-c','exec "$@" 2>&1','awk-case']+args,work)
    text=p['stdout'].decode('utf-8','surrogateescape')
    want=expected(stem)
    return {'expected':want,'output':text,'rc':p['rc'],'timeout':p['timeout'],'oracle_pass':not p['timeout'] and text in want}
