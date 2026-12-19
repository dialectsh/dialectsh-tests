# SPDX-License-Identifier: MIT
"""File-system helpers for the test.support shim (see __init__.py)."""
import collections.abc
import contextlib
import errno
import os
import shutil
import stat
import sys
import unittest

TESTFN_ASCII = "@test_%d_tmp" % os.getpid()
TESTFN_UNICODE = TESTFN_ASCII + "-\xe0\xf2ɘŁğ"
TESTFN_UNENCODABLE = None
TESTFN_UNDECODABLE = None
TESTFN_NONASCII = None
FS_NONASCII = ""
if sys.platform != "win32":
    _encoding = sys.getfilesystemencoding() if hasattr(sys, "getfilesystemencoding") else "utf-8"
    for _char in ("æ", "İ", "Ł", "φ", "К", "א", "،", "ت", "ก",
                  " ", "€"):
        try:
            if os.fsdecode(os.fsencode(_char)) != _char:
                raise UnicodeError
        except (UnicodeError, AttributeError):
            continue
        FS_NONASCII = _char
        break
    try:
        b"\xff".decode(_encoding)
    except UnicodeDecodeError:
        TESTFN_UNDECODABLE = TESTFN_ASCII.encode("ascii") + b"\xff"
    except Exception:
        pass
if FS_NONASCII:
    TESTFN_NONASCII = TESTFN_ASCII + FS_NONASCII
TESTFN = TESTFN_ASCII
SAVEDCWD = os.getcwd()


def _missing_ok(func, path):
    try:
        func(path)
    except FileNotFoundError:
        pass
    except NotADirectoryError:
        pass


def unlink(filename):
    _missing_ok(os.unlink, filename)


def rmdir(dirname):
    _missing_ok(os.rmdir, dirname)


def _make_searchable(path):
    """Give every directory below PATH owner rwx so that a second removal pass can list it."""
    try:
        os.chmod(path, stat.S_IRWXU)
    except OSError:
        pass
    try:
        names = os.listdir(path)
    except OSError:
        return
    for name in names:
        child = os.path.join(path, name)
        if os.path.isdir(child) and not os.path.islink(child):
            _make_searchable(child)


def rmtree(path):
    """Remove PATH recursively; a missing path is fine, unreadable directories are made searchable."""
    if not os.path.lexists(path):
        return
    if not os.path.isdir(path) or os.path.islink(path):
        unlink(path)
        return
    try:
        shutil.rmtree(path)
    except FileNotFoundError:
        pass
    except OSError:
        _make_searchable(path)
        shutil.rmtree(path, ignore_errors=not os.path.lexists(path))


def create_empty_file(filename):
    with open(filename, "wb"):
        pass


def make_bad_fd():
    fd = os.open(TESTFN, os.O_WRONLY | os.O_CREAT)
    try:
        return fd
    finally:
        os.close(fd)
        unlink(TESTFN)


@contextlib.contextmanager
def temp_dir(path=None, quiet=False):
    import tempfile
    created = False
    if path is None:
        path = tempfile.mkdtemp()
        created = True
    else:
        try:
            os.mkdir(path)
            created = True
        except OSError as exc:
            if not quiet:
                raise
            import warnings
            warnings.warn("tests may fail, unable to create temporary directory %r: %s" % (path, exc),
                          RuntimeWarning, stacklevel=3)
    if created:
        pid = os.getpid()
    try:
        yield path
    finally:
        if created and pid == os.getpid():
            rmtree(path)


@contextlib.contextmanager
def change_cwd(path, quiet=False):
    saved = os.getcwd()
    try:
        os.chdir(path)
    except OSError as exc:
        if not quiet:
            raise
        import warnings
        warnings.warn("tests may fail, unable to change the current working directory to %r: %s"
                      % (path, exc), RuntimeWarning, stacklevel=3)
    try:
        yield os.getcwd()
    finally:
        os.chdir(saved)


@contextlib.contextmanager
def temp_cwd(name="tempcwd", quiet=False):
    with temp_dir(path=name, quiet=quiet) as path:
        with change_cwd(path, quiet=quiet) as cwd:
            yield cwd


@contextlib.contextmanager
def temp_umask(umask):
    old = os.umask(umask)
    try:
        yield
    finally:
        os.umask(old)


@contextlib.contextmanager
def open_dir_fd(path):
    fd = os.open(path, os.O_RDONLY)
    try:
        yield fd
    finally:
        os.close(fd)


def fd_count():
    try:
        return len(os.listdir("/proc/self/fd")) - 1
    except OSError:
        raise unittest.SkipTest("fd_count needs /proc/self/fd")


class FakePath:
    """A simple os.PathLike implementation; __fspath__ may return or raise its payload."""

    def __init__(self, path):
        self.path = path

    def __repr__(self):
        return "<FakePath %r>" % (self.path,)

    def __fspath__(self):
        if isinstance(self.path, BaseException) or (
                isinstance(self.path, type) and issubclass(self.path, BaseException)):
            raise self.path
        return self.path


class EnvironmentVarGuard(collections.abc.MutableMapping):
    """Set and unset environment variables for a test, restoring them on exit."""

    def __init__(self):
        self._environ = os.environ
        self._changed = {}

    def __getitem__(self, envvar):
        return self._environ[envvar]

    def __setitem__(self, envvar, value):
        if envvar not in self._changed:
            self._changed[envvar] = self._environ.get(envvar)
        self._environ[envvar] = value

    def __delitem__(self, envvar):
        if envvar not in self._changed:
            self._changed[envvar] = self._environ.get(envvar)
        if envvar in self._environ:
            del self._environ[envvar]

    def keys(self):
        return self._environ.keys()

    def __iter__(self):
        return iter(self._environ)

    def __len__(self):
        return len(self._environ)

    def set(self, envvar, value):
        self[envvar] = value

    def unset(self, envvar, *envvars):
        for name in (envvar,) + envvars:
            del self[name]

    def copy(self):
        return dict(self)

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        for k, v in self._changed.items():
            if v is None:
                if k in self._environ:
                    del self._environ[k]
            else:
                self._environ[k] = v
        os.environ = self._environ
        return False


_can_symlink = None


def can_symlink():
    global _can_symlink
    if _can_symlink is None:
        src = os.path.abspath(TESTFN)
        link = src + "can_symlink"
        try:
            os.symlink(src, link)
            _can_symlink = True
        except (OSError, NotImplementedError, AttributeError):
            _can_symlink = False
        else:
            os.remove(link)
    return _can_symlink


def skip_unless_symlink(test):
    return test if can_symlink() else unittest.skip("requires symlink support")(test)


_can_hardlink = None


def can_hardlink():
    global _can_hardlink
    if _can_hardlink is None:
        _can_hardlink = hasattr(os, "link")
    return _can_hardlink


def skip_unless_hardlink(test):
    return test if can_hardlink() else unittest.skip("requires hardlink support")(test)


_can_chmod = None


def can_chmod():
    global _can_chmod
    if _can_chmod is None:
        if not hasattr(os, "chmod"):
            _can_chmod = False
            return False
        try:
            with open(TESTFN, "wb"):
                pass
            os.chmod(TESTFN, 0o555)
            ro = os.stat(TESTFN).st_mode & 0o777
            os.chmod(TESTFN, 0o777)
            rw = os.stat(TESTFN).st_mode & 0o777
            _can_chmod = ro == 0o555 and rw == 0o777
        except OSError:
            _can_chmod = False
        finally:
            unlink(TESTFN)
    return _can_chmod


def skip_unless_working_chmod(test):
    return test if can_chmod() else unittest.skip("requires working os.chmod()")(test)


def can_xattr():
    return False


def skip_unless_xattr(test):
    return unittest.skip("extended attributes are not probed by the shim")(test)


def _dac_override():
    return hasattr(os, "geteuid") and os.geteuid() == 0


def skip_if_dac_override(test):
    return unittest.skipIf(_dac_override(), "incompatible with CAP_DAC_OVERRIDE")(test)


def skip_unless_dac_override(test):
    return unittest.skipUnless(_dac_override(), "requires CAP_DAC_OVERRIDE")(test)


@contextlib.contextmanager
def subst_drive(path):
    raise unittest.SkipTest("Windows-only (subst)")
    yield


def _longpath(path):
    return path


def save_mode(path, *, quiet=False):
    @contextlib.contextmanager
    def manager():
        mode = os.stat(path).st_mode
        try:
            yield
        finally:
            os.chmod(path, mode)
    return manager()


def fs_is_case_insensitive(directory):
    return False
