#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Install exactly the recorded reference releases; never fetch compatibility suites."""
import argparse,hashlib,os,pathlib,shutil,subprocess,tarfile,tomllib,urllib.request,zipfile
ROOT=pathlib.Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--prefix',required=True);p.add_argument('--only',nargs='*');p.add_argument('--jobs',type=int,default=4);a=p.parse_args()
prefix=pathlib.Path(a.prefix).resolve();prefix.mkdir(parents=True,exist_ok=True);bindir=prefix/'bin';bindir.mkdir(exist_ok=True)
work=ROOT/'.tmp/reference-build';work.mkdir(parents=True,exist_ok=True)
lock=tomllib.loads((ROOT/'ci/reference-sources.toml').read_text())['tools']
if a.only:
 unknown=set(a.only)-set(lock)
 if unknown:p.error('unknown tools: '+', '.join(sorted(unknown)))
LIMIT=['/bin/bash','-c','ulimit -v 4000000; ulimit -u 2000; exec nice -n 10 timeout -k 2 60 "$@"','reference-build']
def fetch(item):
 file=work/item['url'].rsplit('/',1)[1]
 if not file.exists() or hashlib.sha256(file.read_bytes()).hexdigest()!=item['sha256']:
  temp=file.with_suffix(file.suffix+'.part')
  with urllib.request.urlopen(urllib.request.Request(item['url'],headers={'User-Agent':'dialectsh-compat'}),timeout=120) as r,temp.open('wb') as out:shutil.copyfileobj(r,out)
  if hashlib.sha256(temp.read_bytes()).hexdigest()!=item['sha256']:raise SystemExit('SHA256 mismatch: '+item['url'])
  temp.replace(file)
 return file

def command(args,cwd,tries=1,env=None):
 e=dict(os.environ,PATH=str(bindir)+':'+os.environ.get('PATH','/usr/bin:/bin'),FORCE_UNSAFE_CONFIGURE='1',LC_ALL='C',TMPDIR=str(work))
 if env:e.update(env)
 for attempt in range(tries):
  r=subprocess.run(LIMIT+list(map(str,args)),cwd=cwd,env=e)
  if r.returncode==0:return
  if r.returncode not in [124,137] or attempt+1==tries:raise SystemExit('reference build command failed: '+str(args))

for name in ['make']+[n for n in lock if n!='make']:
 if a.only and name not in a.only:continue
 item=lock[name];archive=fetch(item);dest=work/(name+'-'+item['version']);marker=prefix/('.'+name+'-'+item['version'])
 if marker.exists():print(name+': already installed');continue
 if not dest.exists():
  dest.mkdir()
  if archive.suffix=='.zip':
   with zipfile.ZipFile(archive) as z:
    for member in z.infolist():
     rel=pathlib.PurePosixPath(member.filename)
     if rel.is_absolute() or '..' in rel.parts:raise SystemExit('unsafe ZIP member')
    z.extractall(dest)
  else:
   with tarfile.open(archive) as t:t.extractall(dest,filter='data')
 children=list(dest.iterdir());source=children[0] if len(children)==1 and children[0].is_dir() else dest
 if item['kind']=='binary':
  if name=='cmake':
   # CMake needs its share tree and helper executables beside its binary.
   shutil.copytree(source,prefix,dirs_exist_ok=True)
  else:
   exe=next(x for x in dest.rglob(name) if x.is_file());shutil.copy2(exe,bindir/name);(bindir/name).chmod(0o755)
 else:
  applied=source/'.compat-patches-applied'
  if item.get('patches') and not applied.exists():
   for patch in item['patches']:command(['patch','--batch','-p0','-i',fetch(patch)],source)
   applied.touch()
  flags=['--prefix='+str(prefix)]
  cflags='-O2 -std=gnu17 -Wno-error=implicit-int -Wno-error=implicit-function-declaration'
  if name in ['bash','make','coreutils','gawk','grep','sed','findutils','gzip','tar']:flags+=['--disable-nls']
  if name=='make':flags+=['--without-guile']
  if name=='jq':flags+=['--with-oniguruma=builtin','--disable-docs','--disable-maintainer-mode']
  if name=='zsh':flags+=['--without-tcsetpgrp','--disable-dynamic']
  command(['./configure','--cache-file=config.cache']+flags,source,tries=3,env={'CFLAGS':cflags})
  make=str(bindir/'make') if (bindir/'make').exists() else '/usr/bin/make'
  command([make,'-j'+str(a.jobs)],source,tries=12)
  command([make,'install'],source,tries=3)
 marker.write_text(item['sha256']+'\n')
print('Reference tools installed. Export PATH and COMPAT_REFERENCE_PATH with '+str(bindir)+' first.')
