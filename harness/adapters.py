# SPDX-License-Identifier: MIT
"""Suite adapters. Borrowed programs are read exclusively from provenance-covered imports."""
import ast,base64,fnmatch,json,os,pathlib,re,shlex,shutil,tempfile
from collections import Counter
from common import ROOT,TMP,LIMIT,run,norm,result,clean,module
H=ROOT/'harness'
DEFAULT_JUST=['--list','--summary','--evaluate','-n','','r','a','-n r '+' '.join('x%d'%i for i in range(40))]
REFS={'bash-cases':('BASH_REF','bash'),'make-cases':('GNU_MAKE','make'),'just-features':('JUST_REF','just'),'nu-diff':('NU','nu'),'nu-cases':('NU','nu'),'nu-conformance':('NU','nu'),'jq':('JQ_REF','jq'),'posix':('POSIX_REF','bash'),'zsh-ztst':('ZSH_REF','zsh')}

def reference(suite):
    env,name=REFS[suite]; val=os.environ.get(env)
    if val:return shutil.which(val) or (val if os.access(val,os.X_OK) else None)
    if name=='nu' and os.access('/opt/bin/nu',os.X_OK):return '/opt/bin/nu'
    return shutil.which(name)

def definitions(file,names,namespace):
    tree=ast.parse(file.read_text());tree.body=[n for n in tree.body if isinstance(n,(ast.FunctionDef,ast.AsyncFunctionDef)) and n.name in names]
    exec(compile(tree,str(file),'exec'),namespace);return namespace

NU=definitions(H/'nu/conf.py',['header','platforms','norm','judge'],{'re':re,'realnu':False})
ZSH=definitions(H/'zsh/ztst.py',['parse'],{'re':re})

def parse_nu(file):
    feat=None;buf=[];out=[]
    for l in file.read_text().split('\n')+['@@']:
        if re.fullmatch(r'#[a-z][a-z0-9-]*',l):
            if buf and feat:out.append((feat,'\n'.join(buf).strip('\n')))
            buf=[];feat=l[1:]
        elif l=='@@':
            if buf and feat:out.append((feat,'\n'.join(buf).strip('\n')))
            buf=[]
        else:buf.append(l)
    return [(f,s) for f,s in out if s]

def cases(suite):
    if suite=='bash-cases':return [{'id':p.stem,'path':str(p.relative_to(ROOT))} for p in sorted((H/'bash/cases').glob('*.sh'))]
    if suite=='make-cases':return [{'id':p.stem,'path':str(p.relative_to(ROOT))} for p in sorted((H/'make/cases').glob('*.mk'))]
    if suite=='just-features':
        out=[]
        for d in ['features','errors','cli']:
            for p in sorted((H/'just'/d).glob('*.justfile')):
                cf=p.with_suffix('.cases'); cs=cf.read_text().splitlines() if cf.exists() else DEFAULT_JUST
                for i,c in enumerate(cs):out.append({'id':f'{d}/{p.stem}/{i}','path':str(p.relative_to(ROOT)),'args':shlex.split(c)})
        return out
    if suite in ['nu-diff','nu-cases']:
        out=[]
        for i,(feat,src) in enumerate(parse_nu(H/'nu'/('diff.src' if suite=='nu-diff' else 'cases.src'))):
            opts={};ls=src.split('\n')
            while ls and ls[0].startswith('#:'):
                k,_,v=ls.pop(0)[2:].partition(' ');opts[k]=v
            manual=any(l.startswith('>>>') for l in ls)
            if manual:continue # dialectsh-only probes belong to production, not upstream compatibility
            out.append({'id':str(i),'src':'\n'.join(ls),'opts':opts,'feature':feat})
        return out
    if suite=='nu-conformance':
        out=[]
        for p in sorted((ROOT/'nu-conformance/tests').rglob('*.nu')):
            if any(x.endswith('.files') for x in p.parts):continue
            h=NU['header'](str(p))
            if h.get('status','active')=='pending' or 'linux' not in NU['platforms'](h):continue
            out.append({'id':str(p.relative_to(ROOT/'nu-conformance/tests')),'path':str(p.relative_to(ROOT)),'h':h})
        return out
    if suite=='jq':
        out=[]
        for fn in ['jq','onig','base64','uri','optional']:
            lines=(ROOT/f'jq-1.8.2/tests/{fn}.test').read_text().splitlines();i=0
            while i<len(lines):
                if not lines[i].strip() or lines[i].lstrip().startswith('#'):i+=1;continue
                start=i+1;fail=lines[i].startswith('%%FAIL');ignore=fail and 'IGNORE MSG' in lines[i]
                if fail:i+=1
                prog=lines[i];i+=1;block=[]
                while i<len(lines) and lines[i].strip() and not lines[i].lstrip().startswith('#'):block.append(lines[i]);i+=1
                out.append({'id':f'{fn}:{start}','prog':prog,'input':(block[0]+'\n') if not fail and block else 'null\n','fail':fail,'ignore':ignore,'expected':block if fail else block[1:]})
        return out
    if suite=='posix':
        contested=set(json.loads((ROOT/'golden/posix/contested-ids.json').read_text()))
        return [c for c in map(json.loads,(ROOT/'golden/posix/manifest.jsonl').read_text().splitlines()) if not c['excluded'] and c['id'] not in contested]
    if suite=='zsh-ztst':
        out=[]
        for p in sorted((ROOT/'zsh/Test').glob('*.ztst')):
            prep,ts=ZSH['parse'](str(p))
            for i,t in enumerate(ts):out.append({'id':f'{p.name}/{i}','prep':prep,'t':t})
        return out
    raise ValueError('unknown suite '+suite)

def execute(suite,c,exe,work,is_dsh):
    clean(work);clean(work.parent/'home'); env={'XDG_CACHE_HOME':str(TMP/'cache'), 'PATH':os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin'),'HOME':str(work.parent/'home')}
    if suite=='bash-cases':
        p=run([exe,ROOT/c['path']],work,env=env)
        # Original driver strips shell executable spellings and the case directory from stderr only.
        for b in [str(exe).encode(),b'/usr/bin/bash']:p['stderr']=p['stderr'].replace(b,b'bash')
        p['stderr']=p['stderr'].replace(str(H/'bash').encode()+b'/',b'')
        return result(p,work,exe,files=True)
    if suite=='make-cases':
        shutil.copy2(ROOT/c['path'],work/'Makefile');steps=[]
        # Give recursive $(MAKE) the same argv[0], with every invocation bounded.
        bindir=work.parent/'bin';bindir.mkdir(exist_ok=True);link=bindir/'make'
        link.write_text('#!/bin/bash\nulimit -v 4000000; ulimit -u 2000\nexec timeout -k 2 60 '+shlex.quote(str(exe))+' "$@"\n');link.chmod(0o755)
        env['PATH']=str(bindir)+':'+os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')
        for l in (ROOT/c['path']).read_text().splitlines():
            if l.startswith('#! '):
                setup=run(['/usr/bin/bash','-c',l[3:]],work,env=env)
                if setup['timeout']:return {'timeout':True,'steps':steps}
            elif l.startswith('#>'):
                p=run([str(link)]+shlex.split(l[2:]),work,env=env);steps.append(result(p,work,exe))
        return {'steps':steps,'timeout':any(x['timeout'] for x in steps)}
    if suite=='just-features':
        source=ROOT/c['path'];shutil.copy2(source,work/'justfile');setup=source.with_suffix('.setup')
        if setup.exists():
            r=run(['/usr/bin/bash','-c',setup.read_text()],work,env=env)
            if r['rc']:return {'timeout':r['timeout'],'setup_error':r['rc']}
        args=list(c['args']);cwd=work
        if args and args[0].startswith('@cwd='):cwd=work/args.pop(0)[5:]
        env.update(JUST_TEST_SET_VAR='setval')
        p=run([exe]+args,cwd,env=env)
        p['stdout']=re.sub(rb'^dialectsh \S+ \(just (\S+) compatible subset\)$',rb'just \1',p['stdout'],flags=re.M)
        return result(p,work,exe)
    if suite in ['nu-diff','nu-cases']:
        args=[exe] if is_dsh else [exe,'-n']
        if 'file' in c['opts']:
            (work/'s.nu').write_text(c['src']+'\n');args+=['s.nu']+c['opts']['file'].split()
        else:args+=['-c']+(['--'] if c['src'].startswith('-') else [])+[c['src']]
        p=run(args,work,env=dict(env,NU_DIFF='1'),tmpfs_cwd=suite=='nu-diff')
        err=p['stderr'].decode(errors='replace');error=any(l.startswith('Error') or 'unsupported' in l for l in err.split('\n')) or (err.strip()!='' and 'Warning:' not in err)
        r=result(p,work,exe,stderr=False)
        if suite=='nu-diff':r['error']=bool(error)
        return r
    if suite=='nu-conformance':
        source=ROOT/c['path'];fx=source.with_suffix('.files');script=source
        if fx.is_dir():
            shutil.copytree(fx,work,dirs_exist_ok=True);shutil.copy2(source,work/source.name);script=work/source.name
        args=[exe,'--no-config-file']
        if c['h'].get('expect')=='parses':args+=['-c','nu-check --debug '+json.dumps(str(script))]
        else:args+=['--error-style','plain',str(script)]
        p=run(args,work,env=env);cls,why=NU['judge'](c['h'],p['rc'],p['stdout'].decode(errors='replace'),p['stderr'].decode(errors='replace'),p['timeout'])
        # Matching upstream judgement is the conformance contract, including error code and phase.
        return {'class':cls,'timeout':p['timeout'],'oracle_pass':cls=='pass'}
    if suite=='jq':
        args=[exe,'-L',str(ROOT/'jq-1.8.2/tests/modules'),'-c',c['prog']]
        p=run(args,work,input=c['input'].encode(),env=env)
        if c['fail']:
            msg=p['stderr'].decode(errors='replace');good=p['rc'] not in (0,124,137) and 'unsupported:' not in msg
            if not c['ignore']:
                # CLI adds source context; the internal snapshot harness checks the same diagnostic text without context.
                good=good and all(l in msg for l in c['expected'])
            return {'compile_failure':good,'timeout':p['timeout'],'oracle_pass':good}
        try:values=[json.loads(l) for l in p['stdout'].splitlines()];want=[json.loads(l) for l in c['expected']]
        except (ValueError,TypeError,RecursionError):return {'parse_error':True,'timeout':p['timeout'],'oracle_pass':False}
        return {'values':values,'timeout':p['timeout'],'oracle_pass':values==want}
    if suite=='posix':
        driver=module('posixdriver',H/'posix/run.py')
        base=work.parent/'posix-base'
        if not base.exists():base.mkdir();driver.make_repo_root(str(base))
        rr=base/'repo';sb=rr/'spec/bin'
        # run_case owns its own isolated directory. The explicit timeout also covers descendants.
        av=LIMIT+[str(exe)]+([] if is_dsh else ['--posix'])
        r=driver.run_case(c,av,str(exe),str(rr),str(sb),10,str(work))
        return {'verdict':r['result'],'timeout':r['result']=='TIMEOUT','oracle_pass':r['result']=='PASS'}
    if suite=='zsh-ztst':
        t=c['t'];stub='ZTST_testdir=$PWD\nZTST_srcdir='+shlex.quote(str(ROOT/'zsh/Test'))+'\nZTST_skip=\nZTST_fd=2\nZTST_verbose=0\nZTST_hashmark() { :; }\nZTST_test() { :; }\n'
        (work/'t.zsh').write_text(stub+'\n'.join(c['prep'])+'\n'+'\n'.join(t['code'])+'\n')
        p=run([exe]+([] if is_dsh else ['-f'])+['t.zsh'],work,env=dict(env,TERM='dumb'))
        got=p['stdout'].decode(errors='replace').split('\n')
        if got and got[-1]=='':got.pop()
        ok=t['st']=='-' or int(t['st'])==p['rc']
        if ok and 'd' not in t['flags']:ok=len(got)==len(t['out']) and all(fnmatch.fnmatchcase(g,e) if k in t['pat'] else g==e for k,(g,e) in enumerate(zip(got,t['out'])))
        return {'verdict':ok,'timeout':p['timeout'],'oracle_pass':ok}
    raise ValueError(suite)

# Extra upstream drivers. Their units are whole upstream driver files, not the inner assertion count.
# These are opt-in until their reference baselines have been recorded.
BASE_CASES=cases
BASE_EXECUTE=execute
REFS.update({'make-upstream':('GNU_MAKE','make'),'bash-upstream':('BASH_REF','bash'),'busybox-ash':('POSIX_REF','bash'),'gawk-programs':('GAWK_REF','gawk'),'toybox':('BASH_REF','bash'),'bats-core':('BASH_REF','bash')})

def cases(suite):
    if suite=='make-upstream':return [{'id':p.relative_to(ROOT/'make/tests/scripts').as_posix()} for p in sorted((ROOT/'make/tests/scripts').glob('*/*')) if p.is_file()]
    if suite=='bash-upstream':return [{'id':p.name} for p in sorted((ROOT/'bash/tests').glob('run-*')) if p.name not in ['run-all','run-minimal','run-gprof']]
    if suite=='busybox-ash':return [{'id':p.relative_to(ROOT/'busybox/shell/ash_test').as_posix()} for p in sorted((ROOT/'busybox/shell/ash_test').rglob('*.tests'))]
    if suite=='gawk-programs':return [{'id':p.name} for p in sorted((ROOT/'gawk/test').glob('*.awk'))]
    if suite=='toybox':return [{'id':p.name} for p in sorted((ROOT/'toybox/tests').glob('*.test')) if p.name not in {'pkill.test','killall.test'}] # User policy: no process selection by pattern.
    if suite=='bats-core':return [{'id':p.name} for p in sorted((ROOT/'bats-core/test').glob('*.bats'))]
    return BASE_CASES(suite)

_HELPER_PATHS={}
def helpers_without(names):
    import hashlib
    search=os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')
    key=hashlib.sha256((search+'|'+','.join(sorted(names))).encode()).hexdigest()[:20]
    if key in _HELPER_PATHS:return _HELPER_PATHS[key]
    dest=TMP/'helper-paths'/key;dest.mkdir(parents=True,exist_ok=True)
    for directory in search.split(':'):
        base=pathlib.Path(directory)
        if not base.is_dir():continue
        for f in base.iterdir():
            if f.name in names or not f.is_file() or not os.access(f,os.X_OK):continue
            target=dest/f.name
            try:target.symlink_to(f.absolute())
            except FileExistsError:pass
    _HELPER_PATHS[key]=str(dest)
    return str(dest)

def wrapper(path,exe,dialect=None):
    path.parent.mkdir(parents=True,exist_ok=True)
    argv=[str(exe)]+(['--dialect',dialect] if dialect and pathlib.Path(exe).name=='dialectsh' else [])
    path.write_text('#!/bin/bash\nulimit -v 4000000; ulimit -u 2000\nexec timeout -k 2 60 '+shlex.join(argv)+' "$@"\n');path.chmod(0o755)
    return str(path)

def execute(suite,c,exe,work,is_dsh):
    if suite not in ['make-upstream','bash-upstream','busybox-ash','gawk-programs','toybox','bats-core']:return BASE_EXECUTE(suite,c,exe,work,is_dsh)
    clean(work);clean(work.parent/'home');env={'XDG_CACHE_HOME':str(TMP/'cache'),'PATH':os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin'),'HOME':str(work.parent/'home')}
    if suite=='make-upstream':
        shutil.copytree(ROOT/'make',work,dirs_exist_ok=True)
        for patch in sorted((ROOT/'make/patches').glob('*.patch')):
            r=run(['patch','-s','-p1','-i',patch],work)
            if r['rc']:raise ValueError('cannot apply '+patch.name)
        (work/'tests/config-flags.pm').write_text("%CONFIG_FLAGS = (AR=>'ar', CC=>'cc', USE_SYSTEM_GLOB=>'no'); 1;\n")
        tool=wrapper(work/'bin/make',exe,'make' if is_dsh else None)
        p=run(['perl',work/'tests/run_make_tests.pl','-srcdir',work,'-make',tool,c['id']],work/'tests',env=env)
        # Counts remain meaningful even when a test script passes only part of its assertions.
        text=p['stdout'].decode(errors='replace');counts=re.findall(r'(\d+)\s*/\s*(\d+)',text)
        out=result(p,work,exe);out['assertion_counts']=counts
        ok=re.search(r'ok\s+\((\d+) passed\)',text);bad=re.search(r'FAILED \((\d+)/(\d+) passed\)',text)
        out['assertions_pass']=int(ok.group(1)) if ok else (int(bad.group(1)) if bad else 0)
        out['assertions_total']=int(ok.group(1)) if ok else (int(bad.group(2)) if bad else 0)
        return out
    if suite=='bash-upstream':
        shutil.copytree(ROOT/'bash/tests',work,dirs_exist_ok=True)
        for tool in ['recho','zecho','printenv','xcase']:
            src=ROOT/f'bash/support/{tool}.c'
            if src.exists():
                cc=run(['cc','-std=gnu17','-w','-I',ROOT/'bash','-I',ROOT/'bash/include','-DHAVE_STDLIB_H','-DHAVE_STRING_H','-DHAVE_UNISTD_H','-o',work/tool,src],work)
                if cc['rc']:raise ValueError('cannot compile bash helper '+tool+': '+cc['stderr'].decode(errors='replace')[:100])
        tool=wrapper(work/'bin/bash',exe,'bash' if is_dsh else None)
        env.update(THIS_SH=tool,BUILD_DIR=str(work.parent),PATH=str(work)+':'+os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin'),BASH_TSTOUT=str(work/'test-output'))
        p=run(['/usr/bin/bash',c['id']],work,env=env)
        return result(p,work,exe)
    if suite=='busybox-ash':
        shutil.copytree(ROOT/'busybox/shell/ash_test',work,dirs_exist_ok=True)
        path=work/c['id'];p=run([exe]+(['--dialect','sh'] if is_dsh else ['--posix'])+[path.name],path.parent,env=env)
        return result(p,work,exe,stderr=False)
    if suite=='gawk-programs':
        shutil.copytree(ROOT/'gawk/test',work,dirs_exist_ok=True)
        name=c['id'];inp=work/(pathlib.Path(name).stem+'.in')
        app=work.parent/'bin/awk';app.parent.mkdir(exist_ok=True)
        if app.exists() or app.is_symlink():app.unlink()
        if is_dsh:os.link(exe,app)
        else:app.symlink_to(exe)
        env['PATH']=str(app.parent)+':'+helpers_without({'awk','gawk'})
        args=[app,'-f',name]+(['--pretty-print=profile.out'] if name.startswith('profile') else ([inp.name] if inp.exists() else []))
        p=run(args,work,env=env)
        return result(p,work,exe)
    if suite=='toybox':
        shutil.copytree(ROOT/'toybox',work,dirs_exist_ok=True)
        (work/'generated/testdir/testdir').mkdir(parents=True,exist_ok=True)
        bindir=work/'bin';bindir.mkdir();applet=c['id'][:-5]
        refapp=shutil.which(applet)
        if is_dsh:
            os.link(exe,bindir/applet)
            env['PATH']=str(bindir)+':'+helpers_without({applet})
        elif refapp:
            (bindir/applet).symlink_to(refapp)
            env['PATH']=str(bindir)+':'+helpers_without({applet})
        else:return {'missing_applet':applet,'timeout':False}
        env.update(TEST_HOST='1',NOREBUILD='1',VERBOSE='quiet')
        p=run(['/usr/bin/bash','scripts/test.sh',applet],work,env=env)
        # The upstream harness emits PASS/FAIL/SKIP; retain all of them for differential comparisons.
        r=result(p,work,exe);text=p['stdout'].decode(errors='replace');r['assertions_pass']=len(re.findall(r'^PASS:',text,re.M));r['assertions_total']=r['assertions_pass']+len(re.findall(r'^FAIL:',text,re.M));return r
    if suite=='bats-core':
        shutil.copytree(ROOT/'bats-core',work,dirs_exist_ok=True)
        tool=wrapper(work/'shim/bash',exe,'bash' if is_dsh else None)
        env.update(PATH=str(work/'shim')+':'+os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin'),BATS_TEST_TIMEOUT='10',BATS_TEST_RETRIES='0')
        p=run([tool,'bin/bats','--formatter','tap','test/'+c['id']],work,env=env)
        r=result(p,work,exe);text=p['stdout'].decode(errors='replace');r['assertions_pass']=len(re.findall(r'^ok [0-9]+(?: |$)',text,re.M));r['assertions_total']=r['assertions_pass']+len(re.findall(r'^not ok [0-9]+(?: |$)',text,re.M));return r

OLDER_CASES=cases
OLDER_EXECUTE=execute
REFS.update({'ninja-cases':('NINJA_REF','ninja'),'task-cases':('TASK_REF','task'),'zsh-cases':('ZSH_REF','zsh')})
def cases(suite):
    if suite=='ninja-cases':return [{'id':p.stem,'path':str(p.relative_to(ROOT))} for p in sorted((H/'ninja/cases').glob('*.sh'))]
    if suite=='zsh-cases':return [{'id':p.stem,'path':str(p.relative_to(ROOT))} for p in sorted((H/'zsh/cases').glob('*.zsh'))]
    if suite=='task-cases':
        out=[]
        for p in sorted((H/'task/cases').glob('*/.cases')):
            for i,l in enumerate(p.read_text().splitlines()):
                if not l or l.startswith('#'):continue
                mode=''
                for prefix in ['@nostderr ','@sorted ','@rc ']:
                    if l.startswith(prefix):mode=prefix.strip('@ ');l=l[len(prefix):];break
                out.append({'id':f'{p.parent.name}/{i}','path':str(p.parent.relative_to(ROOT)),'mode':mode,'cmd':l})
        return out
    return OLDER_CASES(suite)

def execute(suite,c,exe,work,is_dsh):
    if suite not in ['ninja-cases','task-cases','zsh-cases']:return OLDER_EXECUTE(suite,c,exe,work,is_dsh)
    clean(work);clean(work.parent/'home');env={'HOME':str(work.parent/'home'),'XDG_CACHE_HOME':str(TMP/'cache'),'PATH':os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')}
    if suite=='zsh-cases':
        (work/'a/x').mkdir(parents=True);(work/'b').mkdir()
        for rel,data in {'c.txt':'c\n','d.txt':'dd\n','.hid':'','a/x/deep.txt':'','a/e.txt':''}.items():(work/rel).write_text(data)
        (work/'l').symlink_to('c.txt');(work/'d.txt').chmod(0o755);shutil.copy2(ROOT/c['path'],work/'t.zsh')
        p=run([exe]+([] if is_dsh else ['-f'])+['t.zsh'],work,env=env)
        return result(p,work,exe,stderr=False)
    if suite=='task-cases':
        shutil.copytree(ROOT/c['path'],work,dirs_exist_ok=True);(work/'.cases').unlink(missing_ok=True)
        env['T']=str(exe)+('' if is_dsh else ' --color=false')
        p=run(['/usr/bin/bash','-c',c['cmd']],work,env=env)
        if c['mode']=='sorted':
            for k in ['stdout','stderr']:p[k]=b'\n'.join(sorted(p[k].splitlines()))
        r=result(p,work,exe,stderr=c['mode'] not in ['rc','nostderr'],files=c['mode']!='rc')
        if 'files' in r:
            r['files']={k:('present' if k.startswith('.task/') else v) for k,v in r['files'].items()}
        return r
    if suite=='ninja-cases':
        pre='n() { "$N" "$@"; echo "rc=$?"; }\ntick() { sleep 0.03; }\nnerr() { "$N" "$@" 2>&1 | head -1; }\n'
        env['N']=str(exe);env['NINJA_STATUS']='[%f/%t] '
        p=run(['/usr/bin/bash','-c',pre+'. '+shlex.quote(str(ROOT/c['path']))],work,env=env)
        r=result(p,work,exe,files=True)
        r['files']={k:v for k,v in r['files'].items() if pathlib.Path(k).name not in ['.ninja_log','.ninja_deps','.ninja_lock']}
        for f in work.rglob('.ninja_deps'):r['files'][str(f.relative_to(work))]='present'
        for f in work.rglob('.ninja_log'):
            entries={}
            for l in f.read_text().splitlines()[1:]:
                fields=l.split('\t')
                if len(fields)>=5:entries[fields[3]]=fields[4]
            r['files'][str(f.relative_to(work))]=entries
        return r

PRE_REAL_CASES=cases
PRE_REAL_EXECUTE=execute
REFS.update({'make-real':('GNU_MAKE','make'),'ninja-real':('NINJA_REF','ninja')})
def cases(suite):
    if suite=='make-real':
        return [{'id':n,'project':p,'subdir':d,'args':a} for n,p,d,a in [('lua-linux','lua','src',['linux']),('lua-top','lua','.',[]),('lua-echo','lua','src',['echo']),('lpeg','lpeg','.',[]),('zlib','zlib-build','.',[]),('zstd-lib','zstd-build','lib',[]),('awk','awk-build','.', ['-f','makefile'])]]
    if suite=='ninja-real':return [{'id':p,'project':p+'-build','subdir':'build/cmake' if p=='zstd' else '.'} for p in ['zlib','zstd','pcre2']]
    return PRE_REAL_CASES(suite)

def execute(suite,c,exe,work,is_dsh):
    if suite not in ['make-real','ninja-real']:return PRE_REAL_EXECUTE(suite,c,exe,work,is_dsh)
    clean(work);clean(work.parent/'home');shutil.copytree(ROOT/c['project'],work/'src',dirs_exist_ok=True)
    # Provenance metadata is not part of the upstream build fixture.
    for name in ['ORIGIN.toml','MANIFEST.json']:(work/'src'/name).unlink(missing_ok=True)
    env={'HOME':str(work.parent/'home'),'XDG_CACHE_HOME':str(TMP/'cache'),'PATH':os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')}
    steps=[]
    if suite=='make-real':
        tool=wrapper(work.parent/'bin/make',exe)
        env['PATH']=str(work.parent/'bin')+':'+os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')
        cwd=work/'src'/c['subdir'];args=list(c['args'])
        if c['project']=='lpeg':args+=['LUADIR='+str(ROOT/'lua/src')]
        if c['project']=='zlib-build':
            conf=run(['/usr/bin/bash','configure'],cwd,env=env)
            if conf['rc']:return {'setup_error':result(conf,work,exe),'timeout':conf['timeout']}
        steps.append(result(run([tool,'-n']+args,cwd,env=env),work,exe))
        steps.append(result(run([tool,'-j4','CFLAGS=-O0']+args,cwd,env=env),work,exe))
        steps.append(result(run([tool,'CFLAGS=-O0']+args,cwd,env=env),work,exe))
    else:
        tool=wrapper(work.parent/'bin/ninja',exe)
        args=['cmake','-G','Ninja','-S',work/'src'/c['subdir'],'-B',work/'b','-DCMAKE_MAKE_PROGRAM='+tool,'-DCMAKE_BUILD_TYPE=Debug']
        if c['id']=='pcre2':args+=['-DPCRE2_BUILD_TESTS=OFF','-DPCRE2_BUILD_PCRE2GREP=OFF','-DPCRE2_SUPPORT_JIT=OFF']
        if c['id']=='zstd':args+=['-DZSTD_BUILD_TESTS=OFF']
        conf=run(args,work,env=env)
        if conf['rc']:return {'setup_error':result(conf,work,exe),'timeout':conf['timeout']}
        for args in [['-C','b','-j4','-v'],['-C','b','-v']]:
            p=run([tool]+args,work,env=env)
            # Parallel compile scheduling is not observable build behaviour: compare the command multiset.
            lines=p['stdout'].splitlines();commands=sorted(re.sub(rb'^\[[0-9]+/[0-9]+\] ',b'',l) for l in lines if re.match(rb'^\[[0-9]+/[0-9]+\] ',l))
            p['stdout']=b'\n'.join(commands)+b'\n';steps.append(result(p,work,exe))
    return {'steps':steps,'files':sorted(str(p.relative_to(work)) for p in work.rglob('*') if p.is_file() and p.name not in ['.ninja_log','.ninja_deps','CMakeCache.txt'] and 'CMakeFiles' not in p.parts),'timeout':any(x.get('timeout') for x in steps)}

PRE_TABLE_CASES=cases
PRE_TABLE_EXECUTE=execute
REFS['nu-table']=('NU','nu')
def cases(suite):
    if suite=='nu-table':return [{'id':str(i),'src':src} for i,src in enumerate((H/'nu/table-cases.txt').read_text().splitlines()) if src.strip() and not src.startswith('#')]
    return PRE_TABLE_CASES(suite)
def execute(suite,c,exe,work,is_dsh):
    if suite!='nu-table':return PRE_TABLE_EXECUTE(suite,c,exe,work,is_dsh)
    clean(work);clean(work.parent/'home')
    p=run([exe,'--no-config-file','-c',c['src']],work,env={'HOME':str(work.parent/'home'),'XDG_CACHE_HOME':str(TMP/'cache'),'PATH':os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin')})
    return result(p,work,exe)
