#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Offline invariants for the opt-in Python language suites."""
import base64
import json
from pathlib import Path
import subprocess
import sys
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'harness'))
import python
from fingerprints import fingerprint


class PythonSuites(unittest.TestCase):
    def test_completion(self):
        clean = dict(rc=0, timeout=False, stdout=b'PASS 12\n', stderr=b'')
        self.assertEqual(python.checked(clean), 12)
        for changes in [dict(stdout=b''), dict(stdout=b'PASS 0\n'), dict(stdout=b'SKIP\n'),
                        dict(stdout=b'PASS 12\nextra\n'), dict(rc=1), dict(timeout=True),
                        dict(stderr=b'AssertionError\n')]:
            self.assertFalse(python.checked(clean | changes))

    def test_exception_completion(self):
        from python.assertions import Assertions
        case = Assertions()
        pending = case.assertRaises(KeyError)
        self.assertEqual(case.checked, 0)
        with self.assertRaises(AssertionError):
            with pending:
                pass
        with self.assertRaises(TypeError):
            with case.assertRaises(KeyError):
                raise TypeError
        self.assertEqual(case.checked, 0)
        with case.assertRaises(LookupError):
            raise KeyError
        case.assertRaises(ValueError, int, 'oops')
        self.assertEqual(case.checked, 2)

    def test_observations(self):
        registry = tomllib.loads((ROOT / 'harness/SUITES.toml').read_text())['suites']
        sizes = {s['name']: s['cases'] for s in registry}
        versions = tomllib.loads((ROOT / 'golden/REFERENCE-VERSIONS.toml').read_text())['references']
        for suite in python.PROJECTS:
            cases = python.cases(suite)
            lines = (ROOT / 'golden' / suite / 'observations.jsonl').read_text().splitlines()
            header = json.loads(lines[0])
            self.assertEqual(header['suite'], suite)
            self.assertEqual(header['reference'], versions[suite])
            self.assertEqual(header['cases_sha256'], fingerprint(suite, cases))
            self.assertEqual(len(cases), sizes[suite])
            rows = list(map(json.loads, lines[1:]))
            self.assertEqual([r['id'] for r in rows], [c['id'] for c in cases])
            for row in rows:
                r = row['result']
                self.assertEqual((r['rc'], r['stderr'], r['timeout']), (0, '', False))
                self.assertTrue(r['stdout'])
                if suite in python.SELECTIONS:
                    count = r['assertions_pass']
                    self.assertGreater(count, 0)
                    self.assertEqual(count, r['assertions_total'])
                    self.assertEqual(base64.b64decode(r['stdout']), f'PASS {count}\n'.encode())

    def test_isolation(self):
        defaults = subprocess.check_output([ROOT / 'run.sh', '--list'], text=True)
        default_names = {line.partition(':')[0] for line in defaults.splitlines()}
        self.assertTrue(default_names.isdisjoint(python.PROJECTS))
        self.assertEqual(default_names, set(json.loads((ROOT / 'golden/BASELINE.json').read_text())['suites']))
        optional = json.loads((ROOT / 'golden/PYTHON-BASELINE.json').read_text())['suites']
        self.assertEqual(optional, {
            python.METHODS: {'total': 223, 'failures': {}},
            python.PROGRAMS: {'total': 67, 'failures': {}},
        })
        extended = json.loads((ROOT / 'golden/PYTHON-EXTENDED-BASELINE.json').read_text())['suites']
        self.assertEqual(set(extended), {python.EXTENDED})
        self.assertEqual(set(optional) | set(extended), set(python.PROJECTS))
        for suite, expected in (optional | extended).items():
            ids = {case['id'] for case in python.cases(suite)}
            self.assertEqual(expected['total'], len(ids))
            self.assertTrue(set(expected['failures']).issubset(ids))

    def test_source_preserved(self):
        seen = set()
        for suite in python.SELECTIONS:
            for case in python.cases(suite):
                self.assertNotIn(case['id'], seen)
                seen.add(case['id'])
                for real in (True, False):
                    script = python.script(case, unittest=real)
                    self.assertIn(case['body'], script)
                    self.assertNotIn('from test ', script)
                    self.assertIn(case['method'], script.split(case['body'])[-1])


if __name__ == '__main__':
    unittest.main()
