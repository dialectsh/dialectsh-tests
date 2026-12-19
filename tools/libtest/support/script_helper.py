# SPDX-License-Identifier: MIT
"""Child-interpreter helpers for the test.support shim (see __init__.py).

Running a second interpreter with CPython's command-line options is not portable to the frontends this shim
serves, so every helper that would start one skips the calling test. make_script only writes a file.
"""
import os
import unittest


def _no_child(*args, **kwargs):
    raise unittest.SkipTest("child interpreter (script_helper): not provided by the test.support shim")


assert_python_ok = _no_child
assert_python_failure = _no_child
spawn_python = _no_child
run_python_until_end = _no_child
interpreter_requires_environment = lambda: False


def kill_python(p):
    p.stdin.close()
    data = p.stdout.read()
    p.stdout.close()
    p.wait()
    return data


def make_script(script_dir, script_basename, source, omit_suffix=False):
    name = script_basename if omit_suffix else script_basename + os.extsep + "py"
    path = os.path.join(script_dir, name)
    with open(path, "w", encoding="utf-8") as f:
        f.write(source)
    return path


def make_zip_script(*args, **kwargs):
    _no_child()


def make_pkg(pkg_dir, init_source=""):
    os.mkdir(pkg_dir)
    make_script(pkg_dir, "__init__", init_source)
