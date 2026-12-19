# SPDX-License-Identifier: MIT
"""Run selected language tests without importing their containing projects."""
import ast
import base64
import json
import os
from pathlib import Path
import re
import shutil

from common import ROOT, clean, result, run
import more_suites

METHODS = 'python-cpython'
EXTENDED = 'python-cpython-extended'
PROGRAMS = 'python-micropython'
HERE = Path(__file__).parent
SELECTIONS = {METHODS: HERE / 'cases.txt', EXTENDED: HERE / 'extended.txt'}
PROJECTS = {suite: ['cpython-language'] for suite in SELECTIONS}
PROJECTS[PROGRAMS] = ['micropython-basics']
INPUTS = {suite: [HERE / '__init__.py', HERE / 'assertions.py', selection]
          for suite, selection in SELECTIONS.items()}
INPUTS[PROGRAMS] = [HERE / '__init__.py']


def reference():
    return shutil.which(os.environ.get('CPYTHON_REF', 'python3.13'))


def cases(suite):
    project, = PROJECTS[suite]
    if suite == PROGRAMS:
        files = json.loads((ROOT / project / 'MANIFEST.json').read_text())
        return [dict(id=name, path=f'{project}/{name}') for name in sorted(files)
                if re.fullmatch(r'tests/basics/\w+\.py', name)]

    sources, rows, ids = {}, [], set()
    for line in SELECTIONS[suite].read_text().splitlines():
        filename, cls, method = line.split()
        if not re.fullmatch(r'test_\w+\.py', filename):
            raise ValueError(filename)
        path = ROOT / project / 'Lib/test' / filename
        if path not in sources:
            raw = path.read_text(encoding='utf-8')
            sources[path] = ast.parse(raw), raw.splitlines(keepends=True)
        module, lines = sources[path]
        owner, = [c for c in module.body if isinstance(c, ast.ClassDef) and c.name == cls]
        if (owner.decorator_list or [ast.unparse(b) for b in owner.bases] != ['unittest.TestCase']
                or any(getattr(n, 'name', '') in {'setUp', 'setUpClass', 'tearDown', 'tearDownClass'}
                       for n in owner.body)):
            raise ValueError(f'{cls} needs class setup')
        test, = [n for n in owner.body if isinstance(n, ast.FunctionDef) and n.name == method]
        key = f'{path.stem}.{cls}.{method}'
        if key in ids or test.decorator_list or not method.startswith('test'):
            raise ValueError(key)
        ids.add(key)
        body = ''.join(lines[test.lineno - 1:test.end_lineno])
        setup = ''
        if filename == 'test_dictcomps.py':
            setup, = [s for s in lines if s.startswith('g = "Global variable"')]
        rows.append(dict(id=key, path=path.relative_to(ROOT).as_posix(), cls=cls,
                         method=method, line=test.lineno, body=body, setup=setup))
    return rows


def script(case, unittest=False):
    cls, method = case['cls'], case['method']
    if unittest:
        prefix, base = 'import unittest', 'unittest.TestCase'
        driver = f'{cls}("{method}").debug()\nprint("OK")'
    else:
        prefix, base = (HERE / 'assertions.py').read_text(), 'Assertions'
        driver = f'case = {cls}()\ncase.{method}()\nprint("PASS", case.checked)'
    return f"{prefix}\n{case['setup']}class {cls}({base}):\n{case['body']}\n{driver}\n"


def checked(p):
    marker = re.fullmatch(rb'PASS ([1-9][0-9]*)\n', p['stdout'])
    if marker and not p['rc'] and not p['timeout'] and not p['stderr']:
        return int(marker[1])
    return 0


def execute(suite, case, exe, work, is_dsh):
    clean(work)
    source = work / 'case.py'
    command = [exe, '--dialect', 'python'] if is_dsh else [exe, '-I', '-B']
    env = {'DSH_LIB': str(more_suites.RUNTIME)} if is_dsh and more_suites.RUNTIME else {}
    if suite == PROGRAMS:
        source.write_bytes((ROOT / case['path']).read_bytes())
        p = run([*command, source], work, env=env)
        if not is_dsh and (p['rc'] or p['timeout'] or p['stderr'] or not p['stdout'].strip()
                           or b'SKIP' in p['stdout'].splitlines()):
            raise RuntimeError(f'incomplete CPython script: {p!r}')
        observation = result(p, work, exe)
        observation['stdout'] = base64.b64encode(p['stdout']).decode('ascii')
        return classify(p, observation) if p['rc'] or p['stderr'] else observation
    if not is_dsh:
        source.write_text(script(case, unittest=True))
        upstream = run([*command, source], work)
        if (upstream['rc'] or upstream['timeout'] or upstream['stderr']
                or upstream['stdout'] != b'OK\n'):
            raise RuntimeError(f'unittest reference did not complete cleanly: {upstream!r}')
        clean(work)
    source.write_text(script(case))
    p = run([*command, source], work, env=env)
    count = checked(p)
    if not is_dsh and not count:
        raise RuntimeError(f'assertion adapter failed on CPython: {p!r}')
    observation = result(p, work, exe)
    observation.update(assertions_pass=count, assertions_total=count)
    return observation if count else classify(p, observation)


def classify(p, observation):
    errors = re.findall(rb'^([a-zA-Z_]\w*(?:Error|Exception|Exit))(?::|$)', p['stderr'], re.M)
    observation['class'] = (errors[-1].decode() if errors else
                            'unsupported' if b'outside probe:' in p['stderr'] else
                            'syntax' if p['rc'] == 2 else 'incomplete')
    return observation
