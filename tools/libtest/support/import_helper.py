# SPDX-License-Identifier: MIT
"""Import helpers for the test.support shim (see __init__.py)."""
import contextlib
import importlib
import os
import sys
import unittest

from . import _CPYTHON_INTERNAL


def _refuse_internal(name):
    if name.split(".")[0] in _CPYTHON_INTERNAL:
        raise unittest.SkipTest("CPython-internal module %r: not provided by the test.support shim" % name)


def import_module(name, deprecated=False, *, required_on=()):
    _refuse_internal(name)
    try:
        return importlib.import_module(name)
    except ImportError as exc:
        raise unittest.SkipTest(str(exc))


def unload(name):
    sys.modules.pop(name, None)


def forget(modname):
    unload(modname)
    for dirname in sys.path:
        for suffix in (".pyc",):
            path = os.path.join(dirname, modname + suffix)
            if os.path.exists(path):
                try:
                    os.unlink(path)
                except OSError:
                    pass


def import_fresh_module(name, fresh=(), blocked=(), *, deprecated=False, usefrozen=False):
    """Import NAME afresh, with the FRESH modules re-imported and the BLOCKED ones made unimportable.

    Returns None when the import fails; sys.modules is restored afterwards.
    """
    _refuse_internal(name)
    names = [name] + list(fresh) + list(blocked)
    saved = {}
    for n in list(sys.modules):
        if any(n == x or n.startswith(x + ".") for x in names):
            saved[n] = sys.modules.pop(n)
    result = None
    try:
        for n in blocked:
            sys.modules[n] = None
        try:
            for n in fresh:
                importlib.import_module(n)
            result = importlib.import_module(name)
        except ImportError:
            result = None
    finally:
        for n in list(sys.modules):
            if any(n == x or n.startswith(x + ".") for x in names):
                del sys.modules[n]
        sys.modules.update(saved)
    return result


@contextlib.contextmanager
def CleanImport(*module_names, usefrozen=False):
    saved = sys.modules.copy()
    try:
        for name in module_names:
            sys.modules.pop(name, None)
        yield
    finally:
        sys.modules.clear()
        sys.modules.update(saved)


class DirsOnSysPath:
    def __init__(self, *paths):
        self.original_value = sys.path[:]
        self.original_object = sys.path
        sys.path.extend(paths)

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        sys.path = self.original_object
        sys.path[:] = self.original_value
        return False


@contextlib.contextmanager
def ready_to_import(name=None, source=""):
    import tempfile
    from .os_helper import rmtree
    name = name or "spam"
    tempdir = tempfile.mkdtemp()
    try:
        path = os.path.join(tempdir, name + ".py")
        with open(path, "w", encoding="utf-8") as f:
            f.write(source)
        old_module = sys.modules.pop(name, None)
        sys.path.insert(0, tempdir)
        try:
            yield name, path
        finally:
            if tempdir in sys.path:
                sys.path.remove(tempdir)
            sys.modules.pop(name, None)
            if old_module is not None:
                sys.modules[name] = old_module
    finally:
        rmtree(tempdir)


def make_legacy_pyc(source):
    raise unittest.SkipTest("CPython-internal (bytecode files)")


@contextlib.contextmanager
def isolated_modules():
    saved = set(sys.modules)
    try:
        yield
    finally:
        for name in set(sys.modules) - saved:
            del sys.modules[name]


def modules_setup():
    return sys.modules.copy(),


def modules_cleanup(oldmodules):
    sys.modules.clear()
    sys.modules.update(oldmodules)
