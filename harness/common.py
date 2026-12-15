# SPDX-License-Identifier: MIT
import base64, hashlib, importlib.util, json, os, pathlib, shutil, signal, subprocess, tempfile
ROOT=pathlib.Path(__file__).resolve().parents[1]
TMP=ROOT/'.tmp'; TMP.mkdir(exist_ok=True)
(TMP/'os-tmp').mkdir(exist_ok=True)
os.environ['TMPDIR']=str(TMP)
LIMIT=['/usr/bin/bash','-c','ulimit -v 4000000; ulimit -u 2000; exec nice -n 10 timeout -k 2 60 "$@"','compat-limit']
def module(name,path):
    s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m

def run(argv,cwd,input=b'',env=None,tmpfs_cwd=False):
    e=dict(PATH=os.environ.get('COMPAT_REFERENCE_PATH','/usr/bin:/bin'),LANG='C.UTF-8',LC_ALL='C.UTF-8',TZ='UTC',NO_COLOR='1',HOME=str(cwd),TMPDIR=str(TMP),USER='compat',LOGNAME='compat',HOSTNAME='compat',TERM='dumb',SHELL='/usr/bin/bash')
    e.pop('DSH_LIB',None)
    if env:e.update(env)
    with tempfile.TemporaryDirectory(prefix='os-scratch-',dir=TMP) as scratch,tempfile.TemporaryFile(dir=TMP) as out,tempfile.TemporaryFile(dir=TMP) as err,tempfile.TemporaryFile(dir=TMP) as inp:
        e['TMPDIR']=scratch
        pathlib.Path(e['HOME']).mkdir(parents=True,exist_ok=True)
        identity=pathlib.Path(scratch)
        passwd=['root:x:0:0:root:/root:/bin/sh','bin:x:1:1:bin:/bin:/sbin/nologin','daemon:x:2:2:daemon:/sbin:/sbin/nologin','nobody:x:65534:65534:nobody:/nonexistent:/sbin/nologin']
        groups=['root:x:0:','bin:x:1:','daemon:x:2:','nogroup:x:65534:']
        if os.getuid() not in (0,1,2,65534):passwd.append('compat:x:%d:%d:compat:/nonexistent:/bin/bash'%(os.getuid(),os.getgid()))
        if os.getgid() not in (0,1,2,65534):groups.append('compat:x:%d:compat'%os.getgid())
        (identity/'.passwd').write_text('\n'.join(passwd)+'\n');(identity/'.group').write_text('\n'.join(groups)+'\n')
        (identity/'.nsswitch').write_text('passwd: files\ngroup: files\nshadow: files\nhosts: files dns\n')
        (identity/'.hosts').write_text('127.0.0.1 localhost compat\n::1 localhost ip6-localhost compat\n')

        inp.write(input);inp.seek(0)
        sandbox=['bwrap','--ro-bind','/','/','--bind',str(TMP),str(TMP),'--dev','/dev','--proc','/proc','--unshare-pid','--unshare-net','--unshare-uts','--hostname','compat','--die-with-parent']
        sandbox+=['--ro-bind',str(identity/'.passwd'),'/etc/passwd','--ro-bind',str(identity/'.group'),'/etc/group','--ro-bind',str(identity/'.hosts'),'/etc/hosts']
        for nss in ['/etc/nsswitch.conf','/usr/etc/nsswitch.conf']:
            if pathlib.Path(nss).exists():sandbox+=['--ro-bind',str(identity/'.nsswitch'),nss]
        command=list(map(str,argv))
        if tmpfs_cwd:
            # Directory st_size varies with host filesystem allocation. These output-only
            # Nu probes need a deterministic filesystem, including for sort-by-size.
            sandbox+=['--tmpfs','/tmp','--chdir','/tmp']
            command=['/usr/bin/bash','-c','cp -a -- "$1"/. /tmp/; shift; exec "$@"','compat-tmpfs',str(cwd)]+command
        else:sandbox+=['--bind',scratch,'/tmp']
        p=subprocess.Popen(sandbox+LIMIT+command,cwd=cwd,env=e,stdin=inp,stdout=out,stderr=err,start_new_session=True)
        timed=False
        try:p.wait(timeout=63)
        except subprocess.TimeoutExpired:timed=True
        finally:
            try:os.killpg(p.pid,signal.SIGKILL)
            except ProcessLookupError:pass
            p.wait()
        out.seek(0);err.seek(0)
        so=out.read();se=err.read()
        if p.returncode and se.startswith(b'bwrap: '):raise RuntimeError('sandbox setup failed: '+se.decode(errors='replace').splitlines()[0])
        return {'rc':p.returncode,'stdout':so,'stderr':se,'timeout':timed or p.returncode in (124,137,-9,-15)}

def norm(data,work,exe=None):
    if isinstance(data,str):data=data.encode('utf-8','surrogateescape')
    # SHELL is an identical input on both sides, not the tested executable.
    # Protect it when the reference executable itself is /usr/bin/bash.
    shell_tokens=[b'SHELL="/usr/bin/bash"',b'SHELL=/usr/bin/bash']
    for i,token in enumerate(shell_tokens):data=data.replace(token,('@@COMPAT_INPUT_SHELL_%d@@'%i).encode())
    pairs=[(str(work).encode(),b'@WORK@'),(str(pathlib.Path(work).parent).encode(),b'@CASE@'),(str(ROOT).encode(),b'@COMPAT@')]
    if exe:pairs.insert(0,(str(exe).encode(),b'@TOOL@'))
    for src,dst in pairs:data=data.replace(src,dst)
    data=__import__('re').sub(rb'@COMPAT@/\.tmp/os-scratch-[^/\s\"\']+',b'@TMP@',data)
    data=__import__('re').sub(rb'@COMPAT@/\.tmp/helper-paths/[0-9a-f]{20}',b'@HELPERS@',data)
    data=__import__('re').sub(rb'/tmp/GMfifo[0-9]+',b'@FIFO@',data)
    data=__import__('re').sub(rb'fifo:[^ ]*dsh-make-[^ ]*',b'fifo:@FIFO@',data)
    for i,token in enumerate(shell_tokens):data=data.replace(('@@COMPAT_INPUT_SHELL_%d@@'%i).encode(),token)
    return base64.b64encode(data).decode()

def result(p,work,exe=None,stderr=True,files=False):
    r={'rc':p['rc'],'stdout':norm(p['stdout'],work,exe),'timeout':p['timeout']}
    if stderr:r['stderr']=norm(p['stderr'],work,exe)
    if files:
        r['files']={}
        for f in sorted(pathlib.Path(work).rglob('*')):
            rel=f.relative_to(work).as_posix()
            if '/.cache/' in '/'+rel or rel.startswith('.cache/'):continue
            if f.is_symlink():r['files'][rel]='link:'+str(f.readlink())
            elif f.is_file():r['files'][rel]=hashlib.sha256(norm(f.read_bytes(),work,exe).encode()).hexdigest()
            elif f.is_dir():r['files'][rel]='directory'
    return r

def clean(work):
    if work.exists():
        for p in work.rglob('*'):
            if not p.is_symlink():
                try:p.chmod(0o700 if p.is_dir() else 0o600)
                except OSError:pass
        shutil.rmtree(work)
    work.mkdir(parents=True)

def prepare_links(binary):
    binary=pathlib.Path(binary).resolve();sha=hashlib.sha256(binary.read_bytes()).hexdigest()
    dest=TMP/'binaries'/sha/'dialectsh';dest.parent.mkdir(parents=True,exist_ok=True)
    if not dest.exists():
        staging=dest.with_name('dialectsh.'+str(os.getpid()));shutil.copy2(binary,staging);staging.chmod(0o755);os.replace(staging,dest)
    elif hashlib.sha256(dest.read_bytes()).hexdigest()!=sha:raise ValueError('cached dialectsh binary changed')
    links=TMP/'frontends';links.mkdir(exist_ok=True)
    for name in ['dialectsh','dsh','sh','bash','make','just','nu','jq','zsh','ninja','task','dialectsh-nu','dialectsh-zsh','dialectsh-ninja','dialectsh-task','dsh-just','dsh-make']:
        target=links/name
        if target.exists() and not target.is_symlink() and target.stat().st_ino==dest.stat().st_ino:continue
        staging=links/(name+'.'+str(os.getpid()));staging.unlink(missing_ok=True);os.link(dest,staging);os.replace(staging,target)
    return links
