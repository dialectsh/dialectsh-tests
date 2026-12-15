#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Run an adapted original driver for audits, within the same resource limits."""
import argparse,pathlib,shutil,sys,tempfile
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from common import ROOT,TMP,run,prepare_links
p=argparse.ArgumentParser();p.add_argument('--dsh',required=True);p.add_argument('suite',choices=['bash','jq','nu-conf','zsh-ztst','make-diff','just-features','ninja-diff','task-diff','nu-diff','zsh-diff']);p.add_argument('args',nargs='*');a=p.parse_args()
b=prepare_links(a.dsh);binary=b/'dialectsh'
real=TMP/'real-sources';real.mkdir(exist_ok=True)
for alias,name in {'zlib':'zlib-build','zstd':'zstd-build','pcre2':'pcre2-build'}.items():
    link=real/alias
    if not link.is_symlink():link.symlink_to(ROOT/name)
h=ROOT/'harness'
commands={'bash':['/usr/bin/bash',h/'bash/run.sh'],'jq':['/usr/bin/bash',h/'jq/jqtest.sh',b], 'nu-conf':['python3','-I',h/'nu/conf.py','--dsh',binary,'--json',TMP/'legacy-nu.jsonl'], 'zsh-ztst':['python3','-I',h/'zsh/ztst.py'],'make-diff':['/usr/bin/bash',h/'make/diff.sh',b],'just-features':['python3','-I',h/'just/featuretest.py',shutil.which('just') or 'just',b/'dsh-just',h/'just/features',h/'just/errors',h/'just/cli'],'ninja-diff':['/usr/bin/bash',h/'ninja/diff.sh'],'task-diff':['/usr/bin/bash',h/'task/diff.sh'],'nu-diff':['python3','-I',h/'nu/diff.py','--dsh',binary],'zsh-diff':['/usr/bin/bash',h/'zsh/diff.sh']}
(ROOT/'results').mkdir(exist_ok=True)
reference_env={k:v for k,v in __import__('os').environ.items() if k in ['TASK_REF','ZSH_REF','JUST_REF','GNU_MAKE','NU','NINJA_REF','BASH_REF']}
groups=[a.args]
if not a.args and a.suite in ['bash','make-diff']:
    files=sorted((h/('bash/cases' if a.suite=='bash' else 'make/cases')).glob('*.sh' if a.suite=='bash' else '*.mk'))
    groups=[[str(x) if a.suite=='bash' else x.stem for x in files[i:i+8]] for i in range(0,len(files),8)]
code=0
for group in groups:
    with tempfile.TemporaryDirectory(dir=TMP) as d:
        r=run(commands[a.suite]+group,ROOT,env={**reference_env,'XDG_CACHE_HOME':str(TMP/'cache'),'ZTST_DIR':str(ROOT/'zsh/Test'),'ZSH_DSH':str(b/'dialectsh-zsh'),'NINJA_DSH':str(b/'dialectsh-ninja'),'HOME':str(pathlib.Path(d)/'home')})
    sys.stdout.buffer.write(r['stdout']);sys.stderr.buffer.write(r['stderr']);sys.stdout.flush();sys.stderr.flush()
    if r['rc']:code=1
if a.suite=='nu-conf' and (TMP/'legacy-nu.jsonl').exists():shutil.copy2(TMP/'legacy-nu.jsonl',ROOT/'results/legacy-nu.jsonl')
sys.exit(code)
