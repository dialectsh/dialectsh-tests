# SPDX-License-Identifier: MIT
"""Serial real-Makefile comparisons, preserving upstream include/PIC flags."""
import pathlib,re,shutil
from common import ROOT,clean,run,result
from adapters import wrapper

def execute(c,exe,work):
    clean(work);clean(work.parent/'home');shutil.copytree(ROOT/c['project'],work/'src',dirs_exist_ok=True)
    for name in ['ORIGIN.toml','MANIFEST.json']:(work/'src'/name).unlink(missing_ok=True)
    import os
    env={'HOME':str(work.parent/'home'),'XDG_CACHE_HOME':str(ROOT/'.tmp/cache'),'PATH':os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')}
    tool=wrapper(work.parent/'bin/make',exe);env['PATH']=str(work.parent/'bin')+':'+env['PATH']
    cwd=work/'src'/c['subdir'];args=list(c['args'])
    if c['project']=='lpeg':args+=['LUADIR='+str(ROOT/'lua/src'),'COPT=-O0']
    elif c['project']=='lua':args+=['MYCFLAGS=-O0']
    else:args+=['CFLAGS=-O0 -fPIC']
    if c['project']=='zlib-build':
        conf=run(['/usr/bin/bash','configure'],cwd,env=env)
        if conf['rc']:return {'setup_error':result(conf,work,exe),'timeout':conf['timeout']}
    steps=[]
    # The original real.sh runs serial builds. Parallel compiler/error ordering
    # is not stable and would create false differential failures.
    for flags in [['-n'],['-j1'],[]]:
        p=run([tool]+flags+args,cwd,env=env)
        for k in ['stdout','stderr']:p[k]=re.sub(rb'conf_[0-9a-f]{32}',b'conf_@HASH@',p[k])
        steps.append(result(p,work,exe))
    files=sorted(re.sub(r'conf_[0-9a-f]{32}','conf_@HASH@',str(p.relative_to(work))) for p in work.rglob('*') if p.is_file())
    return {'steps':steps,'files':files,'timeout':any(x['timeout'] for x in steps)}
