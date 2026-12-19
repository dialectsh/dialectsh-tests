#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Run the imported CPython 3.13.18 Lib/test modules on dialectsh --dialect python and on CPython.

Usage: python3 -I tools/libtest/run-libtest.py --dsh BUILD-DIR-OR-BINARY [--python PYTHON] [--out DIR]
       [--jobs N] [--timeout SECONDS] [--module test.test_x ...] [--no-python] [--no-dsh]

Each module in tools/libtest/MODULES.txt runs as `-m unittest test.test_x` in its own working and temporary
directory, under `ulimit -v 4000000; ulimit -u 9000` and a timeout, with cpython-libtest/Lib/test and the
test.support shim (tools/libtest/support) staged together as the `test` package. The CPython run is a sanity
check of the shim. Results: DIR/results.json, DIR/results.md and DIR/logs/IMPL/MODULE.log.
"""
import argparse, collections, concurrent.futures, datetime, json, os, pathlib, re, shutil, signal, subprocess, sys
import tempfile, tomllib

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
UPSTREAM = ROOT / 'cpython-libtest' / 'Lib' / 'test'
LIMITS = 'ulimit -v 4000000; ulimit -u 9000'

RAN = re.compile(r'^Ran (\d+) tests? in ', re.M)
FINAL = re.compile(r'^(OK|FAILED|NO TESTS RAN)(?: \(([^)]*)\))?\s*$', re.M)
BLOCK = re.compile(r'^(ERROR|FAIL|UNEXPECTED SUCCESS): (\S+)(?: \(([^)\n]*)\))?[^\n]*\n-{20,}\n(.*?)(?=^={20,}$|^-{20,}$|\Z)',
                   re.M | re.S)
LUA_INTERNAL = re.compile(r'\.lua:\d+:|attempt to (?:index|call|perform|compare|concatenate)|stack traceback:|'
                          r'internal error|PANIC', re.I)


def modules():
    return [x.strip() for x in (HERE / 'MODULES.txt').read_text().splitlines()
            if x.strip() and not x.startswith('#')]


def exclusions():
    data = tomllib.loads((HERE / 'EXCLUDED.toml').read_text())
    return {(e['module'], e.get('impl', 'all')): e['reason'] for e in data.get('exclude', [])}


def stage(base):
    """Lay out base/test: the upstream files plus the shim as test/support."""
    test = base / 'test'
    shutil.copytree(UPSTREAM, test, ignore=shutil.ignore_patterns('__pycache__'))
    if (test / 'support').exists():
        sys.exit('upstream selection must not contain Lib/test/support')
    shutil.copytree(HERE / 'support', test / 'support', ignore=shutil.ignore_patterns('__pycache__'))
    return base


EXC_LINE = re.compile(r'^[A-Za-z_][\w.]*(Error|Exception|Warning|Exit|Interrupt|Failure|SkipTest)\b')


def cause_of(trace):
    lines = [x for x in trace.strip().splitlines() if x.strip()]
    if not lines:
        return '(no traceback)'
    # the last exception line ("SomeError: message"); assertion messages can span several lines after it
    for line in reversed(lines):
        if EXC_LINE.match(line):
            return normalise(line)
    return normalise(lines[-1])


def normalise(line):
    line = re.sub(r'0x[0-9a-fA-F]+', '0x…', line.strip())
    line = re.sub(r'@test_\d+_tmp', '@test_PID_tmp', line)
    line = re.sub(r'^[.EFsxu]+(?=\S*\.lua:)', '', line)     # unittest progress dots before a runtime error
    line = re.sub(r'\S*/(proto/lib/)', r'\1', line)
    line = re.sub(r'\S*/(build/\.\./lib/)', 'proto/lib/', line)
    line = re.sub(r'\S*/stage/test/', 'test/', line)
    return line[:160]


def parse(output, rc, timed_out):
    r = {'run': 0, 'passed': 0, 'failures': 0, 'errors': 0, 'skipped': 0, 'expected_failures': 0,
         'unexpected_successes': 0, 'status': '', 'rc': rc, 'causes': [], 'lua_internal': 0}
    blocks = BLOCK.findall(output)
    failing = set()
    causes = collections.Counter()
    for kind, name, ident, trace in blocks:
        failing.add(ident or name)
        c = cause_of(trace) if kind != 'UNEXPECTED SUCCESS' else 'unexpected success'
        causes[c] += 1
        if LUA_INTERNAL.search(trace):
            r['lua_internal'] += 1
    r['causes'] = [[c, n] for c, n in causes.most_common(5)]
    runs = RAN.findall(output)
    finals = FINAL.findall(output)
    if runs and finals:
        r['run'] = int(runs[-1])
        verdict, detail = finals[-1]
        for item in detail.split(','):
            if '=' in item:
                k, v = item.strip().split('=', 1)
                k = k.strip().replace(' ', '_')
                if k in r:
                    r[k] = int(v)
        load_failed = '_FailedTest' in output or 'unittest.loader.ModuleImportFailure' in output
        bad = len(failing) if blocks else r['failures'] + r['errors']
        r['passed'] = max(0, r['run'] - r['skipped'] - r['unexpected_successes'] - bad)
        if load_failed and r['run'] <= max(1, r['errors']):
            r['status'] = 'load-error'
        elif verdict == 'NO TESTS RAN':
            r['status'] = 'no-tests'
            r['causes'] = [['no tests ran: the module or its load_tests produced an empty suite', 1]]
        else:
            r['status'] = 'ok' if verdict == 'OK' else 'failed'
    if timed_out and not r['status']:
        r['status'] = 'timeout'
    elif not r['status']:
        r['status'] = 'crash'
        tail = [x for x in output.strip().splitlines() if x.strip()]
        r['causes'] = [[normalise(tail[-1]) if tail else '(no output, exit %s)' % rc, 1]]
        if LUA_INTERNAL.search(output):
            r['lua_internal'] += 1
    return r


def run_one(impl, argv, module, stage_dir, work, logs, timeout):
    cwd = work / (impl + '-' + module)
    tmp = cwd / '.tmp'
    tmp.mkdir(parents=True)
    env = {'PATH': os.environ.get('PATH', '/usr/bin:/bin'), 'HOME': str(cwd), 'LC_ALL': 'C.UTF-8', 'LANG': 'C.UTF-8',
           'TZ': 'UTC', 'TMPDIR': str(tmp), 'PYTHONPATH': str(stage_dir), 'PYTHONDONTWRITEBYTECODE': '1',
           'PYTHONIOENCODING': 'utf-8', 'NO_COLOR': '1'}
    cmd = ['sh', '-c', LIMITS + '; exec timeout -k 10 "$0" "$@"', str(timeout), *argv, '-m', 'unittest', module]
    start = datetime.datetime.now()
    p = subprocess.Popen(cmd, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, start_new_session=True)
    timed_out = False
    try:
        out, _ = p.communicate(timeout=timeout + 30)
    except subprocess.TimeoutExpired:
        timed_out = True
        os.killpg(p.pid, signal.SIGKILL)
        out, _ = p.communicate()
    finally:
        # sweep anything the test left in its session (only our own process group)
        try:
            os.killpg(p.pid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            pass
    secs = (datetime.datetime.now() - start).total_seconds()
    text = out.decode('utf-8', 'replace')
    r = parse(text, p.returncode, timed_out or (p.returncode in (124, 137) and secs >= timeout))
    if r['status'] == 'crash':
        # No unittest summary: import the module directly to tell an import failure from a frontend crash.
        probe = ['sh', '-c', LIMITS + '; exec timeout -k 5 60 "$@"', 'sh', *argv, '-c', 'import ' + module]
        q = subprocess.run(probe, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, start_new_session=True)
        ptext = q.stdout.decode('utf-8', 'replace')
        mlines = [x for x in text.strip().splitlines() if x.strip()]
        text += '\n==== import probe (exit %d) ====\n%s' % (q.returncode, ptext)
        ptail = [x for x in ptext.strip().splitlines() if x.strip()]
        # the direct import explains a failed import better; otherwise the run's own last traceback
        # (for example a package's load_tests that hit an ImportError during discovery)
        if q.returncode not in (0, 124, 137) and ptail:
            last, context = ptail[-1], ptext
        else:
            last, context = (mlines[-1] if mlines else ''), '\n'.join(mlines[-40:])
        if re.match(r'^(unittest\.case\.)?SkipTest\b', last):
            r['status'] = 'module-skip'
            r['causes'] = [[normalise(last), 1]]
        elif re.match(r'^[A-Za-z_.]*(Error|Exception|Exit|Interrupt)\b', last) and not LUA_INTERNAL.search(context):
            r['status'] = 'load-error'
            r['causes'] = [[normalise(last), 1]]
    (logs / impl).mkdir(parents=True, exist_ok=True)
    (logs / impl / (module + '.log')).write_text(text)
    shutil.rmtree(cwd, ignore_errors=True)
    r['seconds'] = round(secs, 1)
    return r


def markdown(res, meta):
    lines = ['# CPython Lib/test on the Python frontend', '',
             'Generated by `tools/libtest/run-libtest.py` (`ci/python-libtest.sh`). ' + meta['note'], '',
             '| | value |', '|---|---|']
    for k in ('date', 'dsh', 'dsh_commit', 'python', 'timeout'):
        lines.append('| %s | `%s` |' % (k, meta.get(k, '')))
    for impl in ('python', 'dsh'):
        t = meta['totals'].get(impl)
        if t:
            lines.append('| %s totals | %d modules, %d runnable; %d passed of %d run (%d failures, %d errors, %d skipped); '
                         '%d load errors, %d module skips, %d empty, %d crashes, %d timeouts |' % (
                             impl, t['modules'], t['runnable'], t['passed'], t['run'], t['failures'], t['errors'],
                             t['skipped'], t['load-error'], t['module-skip'], t['no-tests'], t['crash'],
                             t['timeout']))
    lines += ['', '`passed` = run - skipped - unexpected successes - distinct failing tests. Status: ok, failed, '
              'load-error (the module did not import), module-skip (it raised SkipTest on import), no-tests (empty suite), '
              'crash (no unittest summary and the module imports, or a Lua runtime error), timeout, excluded.', '',
              '| Module | CPython run / pass / skip | dialectsh status | run | pass | fail | error | skip | top cause |',
              '|---|---|---|---:|---:|---:|---:|---:|---|']
    for mod in sorted(res):
        py = res[mod].get('python')
        d = res[mod].get('dsh')
        pys = '%s / %s / %s%s' % (py['run'], py['passed'], py['skipped'],
                                  '' if py['status'] in ('ok', 'failed') else ' (' + py['status'] + ')') if py else '-'
        if d:
            cause = d['causes'][0][0].replace('|', '\\|') if d['causes'] else ''
            if d['causes']:
                cause = '%s (%d)' % (cause, d['causes'][0][1])
            lines.append('| %s | %s | %s | %d | %d | %d | %d | %d | %s |' % (
                mod, pys, d['status'], d['run'], d['passed'], d['failures'], d['errors'], d['skipped'],
                cause.replace('`', "'")))
        else:
            lines.append('| %s | %s | - | | | | | | |' % (mod, pys))
    return '\n'.join(lines) + '\n'


def totals(res, impl):
    t = collections.Counter()
    for mod, by in res.items():
        r = by.get(impl)
        if not r:
            continue
        t['modules'] += 1
        t[r['status']] += 1
        if r['status'] in ('ok', 'failed'):
            t['runnable'] += 1
        for k in ('run', 'passed', 'failures', 'errors', 'skipped'):
            t[k] += r[k]
    for k in ('modules', 'runnable', 'run', 'passed', 'failures', 'errors', 'skipped', 'ok', 'failed',
              'load-error', 'module-skip', 'no-tests', 'crash', 'timeout', 'excluded'):
        t.setdefault(k, 0)
    return dict(t)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--dsh', help='dialectsh development build directory or binary')
    ap.add_argument('--python', default=os.environ.get('CPYTHON_REF') or shutil.which('python3.13') or 'python3')
    ap.add_argument('--out', default=str(ROOT / 'results' / 'python-libtest'))
    ap.add_argument('--jobs', type=int, default=6)
    ap.add_argument('--timeout', type=int, default=300)
    ap.add_argument('--module', action='append')
    ap.add_argument('--no-python', action='store_true')
    ap.add_argument('--no-dsh', action='store_true')
    a = ap.parse_args()
    impls = {}
    if not a.no_python:
        impls['python'] = [a.python]
    if not a.no_dsh:
        if not a.dsh:
            ap.error('--dsh is required (or --no-dsh)')
        dsh = pathlib.Path(a.dsh).resolve()
        if dsh.is_dir():
            dsh = dsh / 'dsh'
        impls['dsh'] = [str(dsh), '--dialect', 'python']
    mods = a.module or modules()
    excluded = exclusions()
    out = pathlib.Path(a.out); out.mkdir(parents=True, exist_ok=True)
    logs = out / 'logs'
    (ROOT / '.tmp').mkdir(exist_ok=True)
    res = collections.defaultdict(dict)
    with tempfile.TemporaryDirectory(prefix='libtest-', dir=ROOT / '.tmp') as td:
        td = pathlib.Path(td)
        stage_dir = stage(td / 'stage')
        work = td / 'work'; work.mkdir()
        jobs = []
        with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
            for mod in mods:
                for impl, argv in impls.items():
                    reason = excluded.get((mod, impl)) or excluded.get((mod, 'all'))
                    if reason:
                        res[mod][impl] = {'status': 'excluded', 'reason': reason, 'run': 0, 'passed': 0,
                                          'failures': 0, 'errors': 0, 'skipped': 0, 'causes': [[reason, 0]],
                                          'lua_internal': 0}
                        continue
                    jobs.append((mod, impl, ex.submit(run_one, impl, argv, mod, stage_dir, work, logs, a.timeout)))
            for mod, impl, fut in jobs:
                r = fut.result()
                res[mod][impl] = r
                print('%-7s %-28s %-10s run=%-5d pass=%-5d fail=%-4d err=%-4d skip=%-4d %ss' % (
                    impl, mod, r['status'], r['run'], r['passed'], r['failures'], r['errors'], r['skipped'],
                    r['seconds']), file=sys.stderr, flush=True)
    home = os.path.expanduser('~')
    tilde = lambda x: x.replace(home, '~', 1) if x.startswith(home + os.sep) else x
    pyver = ''
    if 'python' in impls:
        pyver = subprocess.run([a.python, '--version'], capture_output=True, text=True).stdout.strip()
    meta = {'date': datetime.datetime.now().astimezone().isoformat(timespec='seconds'),
            'python': (tilde(a.python) + ' (' + pyver + ')') if 'python' in impls else '',
            'dsh': tilde(impls.get('dsh', [''])[0]),
            'dsh_commit': os.environ.get('DSH_COMMIT', ''), 'timeout': a.timeout,
            'note': 'CPython 3.13.18 test files, unmodified; test.support is our shim, so CPython-internal tests skip '
                    'on both interpreters.'}
    meta['totals'] = {impl: totals(res, impl) for impl in impls}
    (out / 'results.json').write_text(json.dumps({'meta': meta, 'modules': dict(sorted(res.items()))}, indent=1,
                                                 ensure_ascii=False) + '\n')
    (out / 'results.md').write_text(markdown(res, meta))
    print(json.dumps(meta['totals']))


if __name__ == '__main__':
    main()
