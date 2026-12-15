#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Run the POSIX manifest against a shell.

  python3 -I tests/posix/run.py SHELL_CMD [--tag X]... [--suite S]... [--jobs N]
          [--manifest M] [--results OUT.tsv] [--timeout 10] [--all] [--list]

SHELL_CMD is split with shlex (e.g. "dash", "busybox ash", "build/dialectsh sh").
Each case runs in a fresh temp dir with a 10 s timeout; on timeout (and after every
run, to reap stray background jobs) the whole process group is SIGKILLed.
By default excluded and contested cases are skipped; --all runs them too.
Results TSV columns: id suite result exit ms tags detail
"""
import argparse, concurrent.futures as cf, json, os, re, shlex, shutil, signal, subprocess
import sys, tempfile, time
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
OILS_SPEC = os.path.join(ROOT, 'oils-spec', 'spec')
HELPERS = os.path.join(HERE, 'helpers')


def b(s):
    return s.encode('utf-8', 'surrogateescape')


def make_repo_root(base):
    """REPO_ROOT for Oils tests: spec/bin = our py3 helpers (+ vendored non-python helpers),
    spec/testdata = vendored testdata."""
    rr = os.path.join(base, 'repo')
    sb = os.path.join(rr, 'spec', 'bin')
    os.makedirs(sb)
    for fn in os.listdir(os.path.join(OILS_SPEC, 'bin')):
        if not fn.endswith('.py'):
            os.symlink(os.path.join(OILS_SPEC, 'bin', fn), os.path.join(sb, fn))
    for fn in os.listdir(HELPERS):
        os.symlink(os.path.join(HELPERS, fn), os.path.join(sb, fn))
    os.symlink(os.path.join(OILS_SPEC, 'testdata'), os.path.join(rr, 'spec', 'testdata'))
    for fn in ('show-fd-table.sh',):
        p = os.path.join(OILS_SPEC, fn)
        if os.path.exists(p):
            os.symlink(p, os.path.join(rr, 'spec', fn))
    return rr, sb


def cmp_ok(op, a, n):
    return {'==': a == n, '!=': a != n, '>': a > n, '<': a < n, '>=': a >= n, '<=': a <= n}[op]


def run_case(case, shell_argv, shell_str, repo_root, helpers_dir, timeout, base):
    t0 = time.time()
    d = tempfile.mkdtemp(prefix='c-', dir=base)
    cwd = os.path.join(d, 'cwd')
    os.mkdir(cwd)
    try:
        for f in case['files']:
            p = os.path.join(cwd, f['path'])
            os.makedirs(os.path.dirname(p) or cwd, exist_ok=True)
            if f['kind'] == 'dir':
                os.makedirs(p, exist_ok=True)
            elif f['kind'] == 'symlink':
                os.symlink(f['data'].rstrip('\n'), p)
                continue
            else:
                with open(p, 'wb') as fh:
                    fh.write(b(f['data']))
            os.chmod(p, int(f['mode'], 8))
        env = {'PATH': helpers_dir + ':' + os.environ.get('PATH', '/usr/bin:/bin'),
               'HOME': cwd, 'SH': shell_str, 'TMP': cwd, 'TMPDIR': cwd,
               'REPO_ROOT': repo_root, 'PWD': cwd}
        if case['suite'] == 'mksh':
            env.update(LANG='C', ENV='/nonexistent',
                       __progname=os.path.basename(shell_argv[0]),
                       __perlname=shutil.which('perl') or 'perl')
        elif case['suite'] == 'oils':
            env['LC_ALL'] = 'C.UTF-8'
        else:
            env['LANG'] = 'C'
        env.update(case['env'])
        for k in case.get('env_unset', []):
            env.pop(k, None)
        argv = list(shell_argv) + list(case['args'])
        if case['mode'] == 'file':
            sp = os.path.join(d, 'script.sh')
            with open(sp, 'wb') as fh:
                fh.write(b(case['script']))
            argv.append(sp)
            sin = b(case['stdin'] or '')
        else:
            sin = b(case['script'])
        inp, outp, errp = (os.path.join(d, n) for n in ('stdin', 'stdout', 'stderr'))
        with open(inp, 'wb') as fh:
            fh.write(sin)
        status = 'FAIL'
        detail = ''
        rc = None
        with open(inp, 'rb') as fi, open(outp, 'wb') as fo, open(errp, 'wb') as fe:
            try:
                p = subprocess.Popen(argv, stdin=fi, stdout=fo, stderr=fe, cwd=cwd, env=env,
                                     start_new_session=True)
            except OSError as e:
                return dict(id=case['id'], suite=case['suite'], result='FAIL', rc='', ms=0,
                            tags=case['tags'], detail='spawn: %s' % e)
            timed_out = False
            try:
                rc = p.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                timed_out = True
            try:
                os.killpg(p.pid, signal.SIGKILL)   # whole group, also after normal exit
            except (ProcessLookupError, PermissionError):
                pass
            if timed_out:
                p.wait()
        if timed_out:
            status, detail = 'TIMEOUT', 'killed after %ss' % timeout
        else:
            if rc < 0:
                rc = 128 - rc
            with open(outp, 'rb') as fh:
                out = fh.read()
            probs = []
            if case['expected_stdout'] is not None and out != b(case['expected_stdout']):
                probs.append('stdout')
            if case['expected_stdout_pattern'] is not None:
                try:
                    ok = re.fullmatch(case['expected_stdout_pattern'].encode('utf-8', 'surrogateescape'),
                                      out, re.S | re.M)
                except re.error:
                    ok = None
                if not ok:
                    probs.append('stdout-pattern')
            if case['exit_cmp']:
                if not cmp_ok(case['exit_cmp'][0], rc, case['exit_cmp'][1]):
                    probs.append('exit %d not %s %d' % (rc, *case['exit_cmp']))
            elif case['expected_exit'] is not None and rc != case['expected_exit']:
                probs.append('exit %d want %d' % (rc, case['expected_exit']))
            if probs:
                detail = ', '.join(probs)
                if 'stdout' in probs:
                    detail += ' got=%r' % out[:60]
            else:
                status = 'PASS'
        return dict(id=case['id'], suite=case['suite'], result=status, rc=rc if rc is not None else '',
                    ms=int((time.time() - t0) * 1000), tags=case['tags'], detail=detail)
    finally:
        shutil.rmtree(d, ignore_errors=True)


def pct(p, n):
    return '%5.1f%%' % (100.0 * p / n) if n else '   -  '


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('shell')
    ap.add_argument('--tag', action='append', default=[])
    ap.add_argument('--suite', action='append', default=[])
    ap.add_argument('--jobs', type=int, default=os.cpu_count() or 4)
    ap.add_argument('--manifest', default=os.path.join(ROOT, 'golden', 'posix', 'manifest.jsonl'))
    ap.add_argument('--results', default='results.tsv')
    ap.add_argument('--timeout', type=float, default=10)
    ap.add_argument('--all', action='store_true', help='also run excluded and contested cases')
    ap.add_argument('--list', action='store_true', help='only list selected case ids')
    a = ap.parse_args()

    cases = []
    with open(a.manifest, encoding='utf-8') as f:
        for line in f:
            c = json.loads(line)
            cases.append(c)
    skipped = defaultdict(int)
    sel = []
    for c in cases:
        if a.suite and c['suite'] not in a.suite:
            continue
        if a.tag and not all(t in c['tags'] for t in a.tag):
            continue
        if not a.all and c['excluded']:
            skipped['excluded'] += 1
            continue
        if not a.all and c['contested']:
            skipped['contested'] += 1
            continue
        sel.append(c)
    if a.list:
        for c in sel:
            print(c['id'])
        return 0
    shell_argv = shlex.split(a.shell)
    base = tempfile.mkdtemp(prefix='posix-run-')
    try:
        repo_root, helpers_dir = make_repo_root(base)
        t0 = time.time()
        with cf.ThreadPoolExecutor(max_workers=max(1, a.jobs)) as ex:
            results = list(ex.map(lambda c: run_case(c, shell_argv, a.shell, repo_root, helpers_dir,
                                                      a.timeout, base), sel))
        elapsed = time.time() - t0
    finally:
        shutil.rmtree(base, ignore_errors=True)

    with open(a.results, 'w', encoding='utf-8', newline='\n') as f:
        f.write('id\tsuite\tresult\texit\tms\ttags\tdetail\n')
        for r in results:
            f.write('\t'.join([r['id'], r['suite'], r['result'], str(r['rc']), str(r['ms']),
                               ','.join(r['tags']), r['detail'].replace('\t', ' ').replace('\n', ' ')]) + '\n')
    by_suite = defaultdict(lambda: [0, 0])
    by_tag = defaultdict(lambda: [0, 0])
    for r in results:
        ok = r['result'] == 'PASS'
        by_suite[r['suite']][0] += ok
        by_suite[r['suite']][1] += 1
        for t in r['tags']:
            by_tag[t][0] += ok
            by_tag[t][1] += 1
    tp = sum(v[0] for v in by_suite.values())
    tn = sum(v[1] for v in by_suite.values())
    print('shell: %s   cases run: %d in %.1fs   skipped: %s' % (a.shell, tn, elapsed, dict(skipped) or '-'))
    print('\nby suite:')
    for s in sorted(by_suite):
        p, n = by_suite[s]
        print('  %-10s %5d/%-5d %s' % (s, p, n, pct(p, n)))
    print('  %-10s %5d/%-5d %s' % ('TOTAL', tp, tn, pct(tp, tn)))
    print('\nby tag:')
    for t in sorted(by_tag):
        p, n = by_tag[t]
        print('  %-12s %5d/%-5d %s' % (t, p, n, pct(p, n)))
    print('\nresults written to %s' % a.results)
    return 0


if __name__ == '__main__':
    sys.exit(main())
