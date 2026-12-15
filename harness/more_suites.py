# SPDX-License-Identifier: MIT
"""Additional upstream applet suites; pristine imports and translation patches stay separate."""
import base64, binascii, errno, hashlib, json, os, pathlib, re, shutil, signal, stat, subprocess, tempfile
from common import ROOT, TMP, clean, norm

REFS = {s: ('GNU_TAR', 'tar') for s in ('tar-go', 'tar-cpython', 'tar-libarchive', 'tar-busybox')}
REFS.update({s: ('BASH_REF', 'bash') for s in ('toybox-0.8.15', 'busybox-fixes', 'busybox-awk-ported', 'busybox-tar')})
PROJECTS = {s: [s] for s in ('tar-go', 'tar-cpython', 'tar-libarchive', 'tar-busybox', 'toybox-0.8.15', 'busybox-fixes')}
PROJECTS.update({'busybox-awk-ported': ['busybox-fixes', 'bats-core'], 'busybox-tar': ['tar-busybox']})
PROJECTS['busybox-fixes'].append('bats-core')
RUNTIME = None
# These four files invoke process selection by pattern, including helper killall calls.
EXCLUDED_TOYBOX = {'pkill.test', 'killall.test', 'pgrep.test', 'pidof.test'}

def stage_runtime(lib, lua_dir=None):
    lib=pathlib.Path(lib).resolve()
    if not (lib/'runtime.lua').is_file():raise ValueError('runtime.lua missing')
    companion=pathlib.Path(lua_dir).resolve() if lua_dir else lib.parent.parent/'third_party/appubox-lua'
    inputs=[('proto/lib',lib)]
    if companion.is_dir():inputs.append(('third_party/appubox-lua',companion))
    elif (lib/'luacli.lua').exists():raise ValueError('development Lua adapters need third_party/appubox-lua; use --dsh-lua or the original proto/lib path')
    h=hashlib.sha256();inventory={}
    for prefix,source in inputs:
        for f in sorted(source.rglob('*')):
            if f.is_file():
                rel=prefix+'/'+f.relative_to(source).as_posix();data=f.read_bytes()
                h.update(rel.encode());h.update(data);inventory[rel]=hashlib.sha256(data).hexdigest()
    dest=TMP/'runtimes'/h.hexdigest()
    if not dest.exists():
        with tempfile.TemporaryDirectory(prefix='runtime-stage-',dir=TMP) as td:
            stage=pathlib.Path(td)/'staged';stage.mkdir()
            for prefix,source in inputs:shutil.copytree(source,stage/prefix)
            (stage/'INPUTS.json').write_text(json.dumps(inventory,indent=2,sort_keys=True)+'\n')
            dest.parent.mkdir(exist_ok=True)
            try:os.rename(stage,dest)
            except FileExistsError:pass
    return dest/'proto/lib'

def reference(suite):
    var, name = REFS[suite]
    return shutil.which(os.environ.get(var, name))

def translations():
    patch = (ROOT/'busybox-fixes/patches/bats-translations.patch').read_text()
    files = {}
    for section in patch.split('--- /dev/null\n')[1:]:
        header, _, body = section.partition('\n')
        files[header.removeprefix('+++ b/')] = ''.join(l[1:]+'\n' for l in body.splitlines() if l.startswith('+'))
    return files

def cases(suite):
    if suite.startswith('tar-'):
        return [{'id': p.relative_to(ROOT/suite).as_posix()} for p in sorted((ROOT/suite).rglob('*'))
                if p.is_file() and (p.name.endswith(('.tar', '.tar.bz2', '.uu')))]
    if suite == 'toybox-0.8.15':
        return [{'id': p.name} for p in sorted((ROOT/suite/'tests').glob('*.test')) if p.name not in EXCLUDED_TOYBOX]
    if suite in ('busybox-fixes', 'busybox-awk-ported'):
        fn = 'upstream-fixes.bats' if suite == 'busybox-fixes' else 'busybox-ported.bats'
        titles=re.findall(r'^@test "((?:\\.|[^"\\])*)"', translations()[fn], re.M)
        return [{'id': title.replace('\\"','"'), 'file': fn, 'applet': title.split()[0]} for title in titles]
    if suite == 'busybox-tar':
        return [{'id': 'tar.tests'}] + [{'id': 'tar/'+p.name} for p in sorted((ROOT/'tar-busybox/testsuite/tar').iterdir())]
    raise ValueError(suite)

def run(argv, cwd, env=None, input=b''):
    """Only this case's scratch is writable; use the repository's namespace/identity conventions."""
    cwd = pathlib.Path(cwd)
    # All callers keep work, links and data in one private case directory.
    writable = cwd
    while writable.parent != TMP and writable.parent != writable:
        writable = writable.parent
    if writable.parent != TMP:
        raise ValueError('case must live under repository .tmp')
    with tempfile.TemporaryDirectory(dir=writable, prefix='os-') as td:
        scratch = pathlib.Path(td)
        e = dict(PATH='/usr/bin:/bin', LANG='C', LC_ALL='C', TZ='UTC', HOME=str(cwd),
                 TMPDIR=str(scratch), USER='compat', LOGNAME='compat', HOSTNAME='compat', TERM='dumb', SHELL='/usr/bin/bash')
        if env: e.update(env)
        passwd = 'root:x:0:0:root:/root:/bin/sh\nnobody:x:65534:65534:nobody:/nonexistent:/bin/false\n'
        groups = 'root:x:0:\nbin:x:1:\ndaemon:x:2:\nsys:x:3:\nnogroup:x:65534:\n'
        if os.getuid() not in (0, 65534): passwd += f'compat:x:{os.getuid()}:{os.getgid()}:compat:/nonexistent:/bin/bash\n'
        if os.getgid() not in (0, 1, 2, 3, 65534): groups += f'compat:x:{os.getgid()}:compat\n'
        identities = {'passwd': passwd, 'group': groups, 'hosts': '127.0.0.1 localhost compat\n::1 localhost compat\n',
                      'nsswitch.conf': 'passwd: files\ngroup: files\nhosts: files\n'}
        sandbox = ['bwrap', '--ro-bind', '/', '/', '--bind', str(writable), str(writable),
                   '--bind', str(scratch), '/tmp', '--dev', '/dev', '--proc', '/proc',
                   '--unshare-pid', '--unshare-net', '--unshare-uts', '--hostname', 'compat', '--die-with-parent']
        for name, value in identities.items():
            p = scratch/('.'+name); p.write_text(value)
            if pathlib.Path('/etc', name).exists(): sandbox += ['--ro-bind', str(p), '/etc/'+name]
        # Bound non-sparse expansion and logs too. Huge sparse fixtures are reported as limited,
        # never silently accepted as successful extraction coverage.
        limits = ['/usr/bin/bash', '-c', 'ulimit -v 4000000; ulimit -u 9000; ulimit -f 131072; ulimit -c 0; umask 022; exec nice -n 10 timeout -k 2 60 "$@"', 'compat-more']
        with tempfile.TemporaryFile(dir=scratch) as out, tempfile.TemporaryFile(dir=scratch) as err, tempfile.TemporaryFile(dir=scratch) as inp:
            inp.write(input); inp.seek(0)
            p = subprocess.Popen(sandbox+limits+list(map(str, argv)), cwd=cwd, env=e, stdin=inp, stdout=out, stderr=err, start_new_session=True)
            timed = False
            try: p.wait(timeout=63)
            except subprocess.TimeoutExpired: timed = True
            finally:
                try: os.killpg(p.pid, signal.SIGKILL)
                except ProcessLookupError: pass
                p.wait()
            out.seek(0); err.seek(0); so=out.read(4*1024*1024+1); se=err.read(4*1024*1024+1)
        if se.startswith(b'bwrap: '): raise RuntimeError(se.decode(errors='replace'))
        if len(so)>4*1024*1024 or len(se)>4*1024*1024: raise RuntimeError('output exceeds 4 MiB capture bound')
        return dict(rc=p.returncode, stdout=so, stderr=se, timeout=timed or p.returncode in (124, 137, -9, -15),
                    limited=p.returncode in (153, -25) or b'File size limit exceeded' in se or b'File too large' in se)

def links(exe, names, work, is_dsh):
    dest=work/'bin'; dest.mkdir(exist_ok=True)
    # env -i in upstream shell probes drops DSH_LIB; retain the development layout too.
    if is_dsh and RUNTIME: (work/'lib').symlink_to(RUNTIME, target_is_directory=True)
    for name in names:
        p=dest/name
        if is_dsh: os.link(exe, p)
        else:
            ref=shutil.which(name)
            if ref: p.symlink_to(ref)
    # No host fallback for the named command, even when a reference applet is absent.
    helpers=work/'helpers'; helpers.mkdir(exist_ok=True)
    for directory in ('/usr/bin', '/bin'):
        for p in pathlib.Path(directory).iterdir():
            if p.name not in names and not (helpers/p.name).is_symlink() and p.is_file() and os.access(p, os.X_OK):
                (helpers/p.name).symlink_to(p)
    return dest, str(dest)+':'+str(helpers)

def environment(path, is_dsh):
    env={'PATH': path}
    if is_dsh and RUNTIME: env['DSH_LIB']=str(RUNTIME)
    return env

def decode_archive(src, dest):
    if src.suffix != '.uu': shutil.copyfile(src, dest); return
    lines=src.read_bytes().splitlines(); start=next(i for i,l in enumerate(lines) if l.startswith((b'begin ', b'begin-base64 ')))
    if lines[start].startswith(b'begin-base64 '):
        data=base64.b64decode(b''.join(l for l in lines[start+1:] if l!=b'===='))
    else:
        chunks=[]
        for line in lines[start+1:]:
            if line==b'end': break
            if line: chunks.append(binascii.a2b_uu(line))
        data=b''.join(chunks)
    dest.write_bytes(data)

def manifest(directory):
    tree={}; inodes={}
    def walk(parent):
        for p in sorted(parent.iterdir()):
            s=p.lstat()
            yield p,s
            if stat.S_ISDIR(s.st_mode):
                mode=stat.S_IMODE(s.st_mode);p.chmod(mode|0o700)
                try: yield from walk(p)
                finally:p.chmod(mode)
    # Do not follow symlinks, open devices, or read FIFOs from archive fixtures.
    for p,s in walk(directory):
        rel=p.relative_to(directory).as_posix(); mode=stat.S_IMODE(s.st_mode)
        item={'mode': mode}
        if stat.S_ISLNK(s.st_mode): item={'type':'symlink', 'target':os.readlink(p)}
        elif stat.S_ISDIR(s.st_mode): item.update(type='directory')
        elif stat.S_ISREG(s.st_mode):
            key=(s.st_dev,s.st_ino)
            if key in inodes: item.update(hardlink=inodes[key])
            else: inodes[key]=rel
            p.chmod(mode|stat.S_IRUSR)
            try:
                with p.open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
            finally: p.chmod(mode)
            item.update(type='file',size=s.st_size,sha256=digest)
        else: item.update(type='special',kind=stat.S_IFMT(s.st_mode),device=s.st_rdev)
        tree[rel]=item
    return tree

def observe_tar(c, binary, work, env):
    archive=work/'archive'; decode_archive(ROOT/c['project']/c['id'],archive)
    output=work/'out'; output.mkdir()
    listing=run([binary,'-tf',archive],work,env)
    extraction=run([binary,'-xf',archive],output,env)
    return {'rc':extraction['rc'],'list_rc':listing['rc'],'listing':base64.b64encode(listing['stdout']).decode(),
            'extract_rc':extraction['rc'],'tree':manifest(output),
            'timeout':listing['timeout'] or extraction['timeout'], 'limited':listing['limited'] or extraction['limited']}

def execute(suite, c, exe, work, is_dsh):
    clean(work)
    if suite.startswith('tar-'):
        bindir,path=links(exe, ['tar'],work,is_dsh)
        # Honour an explicitly selected GNU tar in record/live mode.
        if not is_dsh:
            (bindir/'tar').unlink(missing_ok=True); (bindir/'tar').symlink_to(exe)
        return observe_tar(dict(c,project=suite),bindir/'tar',work,environment(path,is_dsh))
    if suite=='toybox-0.8.15':
        shutil.copytree(ROOT/suite,work/'source')
        app=c['id'][:-5]; names=[app]+(['bash'] if app=='sh' else [])+(['sed'] if app=='tar' else [])
        # Toybox tar's transformation engine calls sed --tarxform, a private applet
        # protocol. Its matching target sed must be available in the link directory.
        bindir,path=links(exe,names,work,is_dsh)
        env=environment(path,is_dsh); env.update(TEST_HOST='1',NOREBUILD='1',VERBOSE='all')
        (work/'source/generated/testdir/testdir').mkdir(parents=True)
        # sh.test deliberately selects bash under TEST_HOST; its bash link is also the target.
        p=run(['/usr/bin/bash','scripts/test.sh',app],work/'source',env)
    elif suite in ('busybox-fixes','busybox-awk-ported'):
        bindir,path=links(exe,[c['applet']]+(['['] if c['applet']=='test' else []),work,is_dsh)
        (work/c['file']).write_text(translations()[c['file']])
        shutil.copyfile(ROOT/'harness/more-gaps-helper.bash',work/'gaps-helper.bash')
        (work/'data').mkdir(); shutil.copyfile(ROOT/'busybox-fixes/testsuite/bz2_runcnt_overflow.bz2',work/'data/bz2_runcnt_overflow.bz2')
        env=environment(path,is_dsh); env.update(COMPAT_LINKS=str(bindir),AWK=str(bindir/'awk'))
        # Bats filters its preprocessed description before shell quote removal.
        # The unique applet/commit prefix avoids interpreting quotes from a title.
        prefix=c['id'].split(':',1)[0]+':'
        p=run(['/usr/bin/bash',ROOT/'bats-core/bin/bats','--formatter','tap','--filter','^'+re.escape(prefix),c['file']],work,env)
    elif suite=='busybox-tar':
        shutil.copytree(ROOT/'tar-busybox',work/'source')
        bindir,path=links(exe,['tar'],work,is_dsh)
        # Old-style tests use both `tar` and `busybox tar`; this shim dispatches only tar.
        (bindir/'busybox').write_text('#!/bin/bash\n[ "$1" = tar ] || exit 127\nshift\nexec '+__import__('shlex').quote(str(bindir/'tar'))+' "$@"\n'); (bindir/'busybox').chmod(0o755)
        env=environment(path,is_dsh); env.update(ECHO='/usr/bin/echo',bindir=str(bindir),VERBOSE='1',d=str(work/'source/testsuite'),
            OPTIONFLAGS=':FEATURE_SEAMLESS_GZ:GUNZIP:FEATURE_TAR_CREATE:FEATURE_LS_SORTFILES:FEATURE_TAR_GNU_EXTENSIONS:FEATURE_TAR_LONG_OPTIONS:FEATURE_TAR_FROM:FEATURE_TAR_AUTODETECT:FEATURE_TAR_UNAME_GNAME:DESKTOP:UUDECODE:FEATURE_SEAMLESS_XZ:FEATURE_SEAMLESS_BZ2:UNICODE_SUPPORT:LS:')
        if c['id']=='tar.tests':p=run(['/usr/bin/bash',c['id']],work/'source/testsuite',env)
        else:
            (work/'old').mkdir()
            p=run(['/usr/bin/bash','-x','-e',work/'source/testsuite'/c['id']],work/'old',env)
    else: raise ValueError(suite)
    text=p['stdout'].decode(errors='replace'); bats=suite in ('busybox-fixes','busybox-awk-ported')
    passed=len(re.findall(r'^ok \d+(?!.*# skip)',text,re.M)) if bats else len(re.findall(r'^PASS:',text,re.M))
    failed=len(re.findall(r'^not ok \d+',text,re.M)) if bats else len(re.findall(r'^FAIL:',text,re.M))
    skipped=len(re.findall(r'^ok \d+.*# skip',text,re.M)) if bats else len(re.findall(r'^SKIP(?:PED)?:',text,re.M))
    if bats and passed+failed+skipped!=1:raise RuntimeError('Bats selection did not execute exactly one case: '+c['id'])
    if suite=='busybox-tar' and c['id']!='tar.tests': passed=int(p['rc']==0); failed=int(p['rc']!=0)
    return {'rc':p['rc'],'stdout':norm(p['stdout'],work,exe),'stderr':norm(p['stderr'],work,exe),
            'timeout':p['timeout'],'limited':p['limited'],'assertions_pass':passed,'assertions_total':passed+failed,
            'assertions_skipped':skipped,'oracle_pass':p['rc']==0 and passed>0 and failed==0 and not p['limited']}
