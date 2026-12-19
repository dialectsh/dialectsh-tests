# SPDX-License-Identifier: MIT
import hashlib,json,pathlib
from common import ROOT
import python
PROJECTS={'jq':['jq-1.8.2'],'nu-conformance':['nu-conformance'],'posix':['freebsd-sh','oils-spec','mksh'],'zsh-ztst':['zsh'],'make-upstream':['make'],'bash-upstream':['bash'],'busybox-ash':['busybox'],'gawk-programs':['gawk'],'toybox':['toybox'],'bats-core':['bats-core'],'make-real':['lua','lpeg','zlib-build','zstd-build','awk-build'],'ninja-real':['zlib-build','zstd-build','pcre2-build']}
PROJECTS['hush-ported']=['hush']
PROJECTS['onetrue-awk-bugs-fixed']=['onetrue-awk']
PROJECTS.update(python.PROJECTS)
def fingerprint(suite,cases):
    h=hashlib.sha256(json.dumps(cases,sort_keys=True).encode())
    files={ROOT/'harness/adapters.py',ROOT/'harness/common.py'}
    if suite in python.PROJECTS:files.update(python.INPUTS[suite])
    from more_suites import PROJECTS as more_projects
    if suite in more_projects:
        files.update({ROOT/'harness/more_suites.py',ROOT/'harness/more-gaps-helper.bash'})
    if suite=='make-real':files.add(ROOT/'harness/real_make.py')
    if suite=='hush-ported':files.add(ROOT/'harness/upstream_fixtures.py')
    if suite=='onetrue-awk-bugs-fixed':files.add(ROOT/'harness/awk_bugs.py')
    for c in cases:
        if 'path' in c:
            p=ROOT/c['path']
            if p.is_file():
                files.add(p)
                for suffix in ['.setup','.cases']:
                    if p.with_suffix(suffix).exists():files.add(p.with_suffix(suffix))
            elif p.is_dir():files.update(x for x in p.rglob('*') if x.is_file())
    for project in PROJECTS.get(suite,more_projects.get(suite,[])):
        files.add(ROOT/project/'MANIFEST.json');files.update((ROOT/project/'patches').glob('*.patch'))
    if suite=='nu-conformance':files.add(ROOT/'harness/nu/conf.py')
    if suite=='posix':files.add(ROOT/'harness/posix/run.py');files.update((ROOT/'harness/posix/helpers').glob('*.py'))
    for p in sorted(files):
        h.update(p.relative_to(ROOT).as_posix().encode());h.update(p.read_bytes())
    return h.hexdigest()
