# SPDX-License-Identifier: MIT
"""Owner-translated Hush probes judged against retained upstream-derived expectations."""
import json,pathlib,re,shutil
from common import ROOT,clean,run
PROJECT='hush'
def cases():
    # The translated cases are local changes, kept in patch form, never in the raw import.
    patch=(ROOT/'hush/patches/dialectsh-probes.patch').read_text()
    return json.loads('\n'.join(l[1:] for l in patch.splitlines() if l.startswith('+') and not l.startswith('+++')))
def reference(c):
    return {'output':c['expected_flat'],'rc':c['rc'],'timeout':False,'oracle_pass':True}
def execute(c,exe,work):
    clean(work);shutil.copytree(ROOT/'hush',work/'source')
    p=run(['patch','-s','-p1','-i',ROOT/'hush/patches/dialectsh-probes.patch'],work/'source')
    if p['rc']:raise RuntimeError('cannot apply Hush translation patch')
    c=next(x for x in json.loads((work/'source/dialectsh-probes.json').read_text()) if x['id']==c['id'])
    (work/'s.dsh').write_text(c['src']+'\n')
    p=run([exe,'s.dsh'],work)
    text=(p['stdout']+p['stderr']).decode(errors='replace')
    text=re.sub(r'[^ ]*s\.dsh:', 's:',text)
    text=text.replace('\n',' ').replace('\t',' ').rstrip(' ')
    return {'output':text,'rc':p['rc'],'timeout':p['timeout'],'oracle_pass':not p['timeout'] and p['rc']==c['rc'] and text==c['expected_flat']}
