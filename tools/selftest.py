#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Exercise provenance failure cases in a disposable, offline repository."""
import hashlib,json,os,pathlib,shutil,subprocess,sys,tempfile,unittest
ROOT=pathlib.Path(__file__).resolve().parents[1]
class Verification(unittest.TestCase):
 def setUp(self):
  (ROOT/'.tmp').mkdir(exist_ok=True);self.tmp=tempfile.TemporaryDirectory(dir=ROOT/'.tmp');self.root=pathlib.Path(self.tmp.name)
  shutil.copytree(ROOT/'tools',self.root/'tools',ignore=shutil.ignore_patterns('__pycache__'))
  p=self.root/'fixture';p.mkdir();(p/'LICENSE').write_text('MIT\n');(p/'case').write_text('original\n')
  (p/'ORIGIN.toml').write_text('''name = "fixture"
upstream_git = "https://example.invalid/fixture.git"
ref = "v1"
commit = "0123456789012345678901234567890123456789"
commit_date = "2026-01-01T00:00:00Z"
license = "MIT"
imported = "2026-12-11"
license_files = ["LICENSE"]
excluded = []
patches = []
harnesses = []
[[imports]]
upstream = "LICENSE"
local = "LICENSE"
[[imports]]
upstream = "case"
local = "case"
''')
  (p/'MANIFEST.json').write_text(json.dumps({n:{'sha256':hashlib.sha256((p/n).read_bytes()).hexdigest(),'type':'file'} for n in ['LICENSE','case']}))
  self.check('--write-tables',expected=0)
 def tearDown(self):self.tmp.cleanup()
 def check(self,*args,expected):
  r=subprocess.run([sys.executable,'-I',str(self.root/'tools/verify-origins.py'),*args],capture_output=True,text=True)
  self.assertEqual(r.returncode,expected,r.stdout+r.stderr);return r
 def test_valid(self):self.check(expected=0)
 def test_changed_bytes(self):
  (self.root/'fixture/case').write_text('tampered\n');self.assertIn('hash mismatch',self.check(expected=1).stderr)
 def test_uncovered_file(self):
  (self.root/'fixture/extra').write_text('untracked\n');self.assertIn('uncovered file',self.check(expected=1).stderr)
 def test_missing_license(self):
  (self.root/'fixture/LICENSE').unlink();self.assertIn('missing',self.check(expected=1).stderr)
 def test_missing_origin(self):
  (self.root/'orphan').mkdir();(self.root/'orphan/case').write_text('x');self.assertIn('missing ORIGIN',self.check(expected=1).stderr)
 def test_symlink_changed_to_file(self):
  p=self.root/'fixture';(p/'case').unlink();(p/'case').symlink_to('LICENSE');man=json.loads((p/'MANIFEST.json').read_text());man['case']={'type':'symlink','sha256':hashlib.sha256(b'LICENSE').hexdigest()};(p/'MANIFEST.json').write_text(json.dumps(man));self.check(expected=0)
  (p/'case').unlink();(p/'case').write_text('LICENSE');self.assertIn('file type mismatch',self.check(expected=1).stderr)
 def test_update_from_local_git(self):
  upstream=self.root/'.tmp/upstream';upstream.mkdir(parents=True)
  def git(*args):return subprocess.check_output(['git',*args],cwd=upstream,stderr=subprocess.PIPE,text=True).strip()
  git('init','-q','-b','main');git('config','user.name','dialectsh compat');git('config','user.email','compat@invalid')
  (upstream/'LICENSE').write_text('MIT\n');(upstream/'case').write_text('new upstream bytes\n');git('add','.');git('commit','-q','-m','upstream fixture');git('tag','v2');commit=git('rev-parse','HEAD')
  origin=self.root/'fixture/ORIGIN.toml';body=origin.read_text().replace('https://example.invalid/fixture.git',upstream.as_uri());origin.write_text(body)
  r=subprocess.run([sys.executable,'-I',str(self.root/'tools/update.py'),'fixture','v2'],capture_output=True,text=True)
  self.assertEqual(r.returncode,0,r.stdout+r.stderr);self.assertEqual((self.root/'fixture/case').read_text(),'new upstream bytes\n');self.assertIn(commit,origin.read_text());self.check(expected=0)

class RegressionGate(unittest.TestCase):
 def setUp(self):
  self.tmp=tempfile.TemporaryDirectory(dir=ROOT/'.tmp');self.d=pathlib.Path(self.tmp.name)
  self.baseline={'suites':{'sample':{'total':2,'failures':{'case-b':'difference'}}}}
  self.row={'suite':'sample','mode':'golden','total':2,'pass':1,'fail':1,'skipped':0,'harness_errors':0}
  self.detail={'id':'case-b','reference':{'rc':0},'dialectsh':{'rc':1}}
 def tearDown(self):self.tmp.cleanup()
 def check(self,expected):
  (self.d/'baseline.json').write_text(json.dumps(self.baseline));(self.d/'summary.jsonl').write_text(json.dumps(self.row)+'\n');(self.d/'sample.details.jsonl').write_text(json.dumps(self.detail)+'\n')
  p=subprocess.run([sys.executable,'-I',str(ROOT/'tools/check-regressions.py'),'--summary',str(self.d/'summary.jsonl'),'--baseline',str(self.d/'baseline.json')],capture_output=True,text=True)
  self.assertEqual(p.returncode,expected,p.stdout+p.stderr)
 def test_recording_is_not_a_comparison(self):self.row['mode']='record';self.check(1)
 def test_incomplete_count_rejected(self):self.row['pass']=0;self.check(1)
 def test_known_gap_remains_visible(self):self.check(0)
 def test_new_failed_case_rejected(self):self.detail['id']='new-case';self.check(1)
 def test_changed_error_class_rejected(self):self.detail['dialectsh']['class']='wrong-output';self.check(1)
 def test_harness_error_never_accepted(self):self.row['harness_errors']=1;self.check(1)

class HarnessEnvironment(unittest.TestCase):
 def test_shell_input_is_not_normalized_as_tested_binary(self):
  import base64
  sys.path.insert(0,str(ROOT/'harness'))
  from common import norm
  data=b'declare -x SHELL="/usr/bin/bash"\nSHELL=/usr/bin/bash\n'
  self.assertEqual(norm(data,ROOT/'case','/usr/bin/bash'),norm(data,ROOT/'case','/tested/bash'))
  self.assertEqual(base64.b64decode(norm(data,ROOT/'case','/usr/bin/bash')),data)

 @unittest.skipUnless(shutil.which('bwrap'),'bubblewrap is required for execution tests')
 def test_parent_environment_is_not_forwarded(self):
  import os
  sys.path.insert(0,str(ROOT/'harness'))
  from common import run,TMP
  previous=os.environ.get('COMPAT_TEST_INHERITED_MARKER');os.environ['COMPAT_TEST_INHERITED_MARKER']='never-forward'
  try:
   with tempfile.TemporaryDirectory(dir=TMP) as d:
    r=run(['/usr/bin/bash','-c','printf %s "${COMPAT_TEST_INHERITED_MARKER-unset}"'],d)
    self.assertEqual(r['rc'],0);self.assertEqual(r['stdout'],b'unset')
  finally:
   if previous is None:os.environ.pop('COMPAT_TEST_INHERITED_MARKER',None)
   else:os.environ['COMPAT_TEST_INHERITED_MARKER']=previous

 @unittest.skipUnless(shutil.which('bwrap') and os.getuid()>=1000,'canonical execution uses a non-root user and bubblewrap')
 def test_synthetic_identity(self):
  sys.path.insert(0,str(ROOT/'harness'))
  from common import run,TMP
  with tempfile.TemporaryDirectory(dir=TMP) as d:
   r=run(['/usr/bin/bash','-c','whoami; unset HOME; echo ~/x; uname -n'],d)
  self.assertEqual(r['rc'],0);self.assertEqual(r['stdout'],b'compat\n/nonexistent/x\ncompat\n')

if __name__=='__main__':unittest.main()
