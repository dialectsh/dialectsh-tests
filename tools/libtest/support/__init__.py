# SPDX-License-Identifier: MIT
"""A minimal stand-in for CPython's test.support, written for this repository.

It provides only the names the imported CPython 3.13.18 test files use. Anything that depends on CPython
internals (reference counts, object sizes, sub-interpreters, the _testcapi family, big-memory runs, child
interpreters) raises unittest.SkipTest instead of pretending to pass. Test resources (network, cpu, ...) are
all disabled, as with regrtest's default.
"""
import contextlib
import functools
import os
import sys
import time
import unittest

__all__ = []  # every public name below is importable; no star-import contract

verbose = 0
real_max_memuse = 0
max_memuse = 0
failfast = False
use_resources = ()

TEST_SUPPORT_DIR = os.path.dirname(os.path.abspath(__file__))
TEST_HOME_DIR = os.path.dirname(TEST_SUPPORT_DIR)
STDLIB_DIR = os.path.dirname(TEST_HOME_DIR)
REPO_ROOT = os.path.dirname(STDLIB_DIR)
TEST_DATA_DIR = os.path.join(TEST_HOME_DIR, "data")

SHORT_TIMEOUT = 30.0
LONG_TIMEOUT = 300.0
LOOPBACK_TIMEOUT = 10.0
INTERNET_TIMEOUT = 60.0
PLATFORM_TIMEOUT = 60.0

_1M = 1024 * 1024
_1G = 1024 * _1M
_2G = 2 * _1G
_4G = 4 * _1G
MAX_Py_ssize_t = sys.maxsize

MS_WINDOWS = sys.platform == "win32"
is_apple = sys.platform == "darwin"
is_apple_mobile = False
is_android = False
is_emscripten = False
is_wasi = False
is_s390x = False
is_jython = False
Py_DEBUG = hasattr(sys, "gettotalrefcount")
Py_GIL_DISABLED = False
HAVE_ASAN_FORK_BUG = False
unix_shell = "/bin/sh"
has_strftime_extensions = sys.platform != "win32"
has_subprocess_support = True
has_socket_support = True
has_fork_support = hasattr(os, "fork")
# CPython 3.13 makes these blocking-only checks; nothing here runs under a sanitizer.
TEST_MODULES_ENABLED = True

# CPython-internal C extensions must never be importable through this shim, on any interpreter: tests that
# need them then skip (import_helper.import_module) or take their ImportError branch.
_CPYTHON_INTERNAL = ("_testcapi", "_testinternalcapi", "_testlimitedcapi", "_testmultiphase",
                     "_testsinglephase", "_testbuffer", "_testclinic", "_testimportmultiple",
                     "_testexternalinspection", "_xxtestfuzz", "xxsubtype")
for _name in _CPYTHON_INTERNAL:
    sys.modules[_name] = None


class Error(Exception):
    pass


class TestFailed(Error):
    pass


class TestFailedWithDetails(TestFailed):
    def __init__(self, msg, errors, failures):
        TestFailed.__init__(self, msg)
        self.msg = msg
        self.errors = errors
        self.failures = failures


class TestDidNotRun(Error):
    pass


class ResourceDenied(unittest.SkipTest):
    pass


def _skip(reason):
    return unittest.skip(reason)


def _internal(what):
    raise unittest.SkipTest("CPython-internal (" + what + "): not provided by the test.support shim")


# --- resources -------------------------------------------------------------------------------------------

def is_resource_enabled(resource):
    return resource in use_resources


def requires(resource, msg=None):
    if not is_resource_enabled(resource):
        raise ResourceDenied(msg or "Use of the %r resource not enabled" % resource)


def requires_resource(resource):
    if is_resource_enabled(resource):
        return lambda f: f
    return _skip("resource %r is not enabled" % resource)


def _module_decorator(name, reason=None):
    try:
        __import__(name)
    except ImportError:
        return _skip(reason or "requires " + name)
    return lambda f: f


def requires_zlib(reason="requires zlib"):
    return _module_decorator("zlib", reason)


def requires_gzip(reason="requires gzip"):
    return _module_decorator("gzip", reason)


def requires_bz2(reason="requires bz2"):
    return _module_decorator("bz2", reason)


def requires_lzma(reason="requires lzma"):
    return _module_decorator("lzma", reason)


def requires_zstd(reason="requires zstd"):
    return _module_decorator("_zstd", reason)


def requires_fork():
    return unittest.skipUnless(hasattr(os, "fork"), "requires working os.fork()")


def requires_subprocess():
    return unittest.skipUnless(has_subprocess_support, "requires subprocess support")


def requires_working_socket(*, module=False):
    if module:
        if not has_socket_support:
            raise unittest.SkipTest("requires socket support")
        return None
    return unittest.skipUnless(has_socket_support, "requires socket support")


def requires_linux_version(*min_version):
    def decorator(func):
        @functools.wraps(func)
        def wrapper(*args, **kw):
            if sys.platform.startswith("linux"):
                release = os.uname().release.split("-")[0]
                try:
                    have = tuple(int(x) for x in release.split(".")[:len(min_version)])
                except ValueError:
                    have = ()
                if have < tuple(min_version):
                    raise unittest.SkipTest("Linux kernel %s or higher required" % ".".join(map(str, min_version)))
            return func(*args, **kw)
        return wrapper
    return decorator


def requires_mac_ver(*min_version):
    def decorator(func):
        if sys.platform == "darwin":
            return _skip("macOS version checks are not provided by the shim")(func)
        return func
    return decorator


def requires_freebsd_version(*min_version):
    return requires_mac_ver(*min_version)


def _ieee_754():
    try:
        return float.__getformat__("double").startswith("IEEE")
    except Exception:
        pass
    info = getattr(sys, "float_info", None)
    if info is not None:
        return info.mant_dig == 53
    # 2**53 + 1 rounds to 2**53 only in a 53-bit significand
    return float(2 ** 53 + 1) == float(2 ** 53) and 0.1 + 0.2 != 0.3


def requires_IEEE_754(func):
    return unittest.skipUnless(_ieee_754(), "requires IEEE 754 doubles")(func)


def _is_root():
    return hasattr(os, "geteuid") and os.geteuid() == 0


def requires_non_root_user(reason="requires a non-root user"):
    return unittest.skipIf(_is_root(), reason)


def requires_root_user(reason="requires root"):
    return unittest.skipUnless(_is_root(), reason)


def requires_limited_api(func):
    return _skip("CPython-internal (limited C API)")(func)


def requires_specialization(func):
    return _skip("CPython-internal (specializing interpreter)")(func)


def requires_debug_ranges(reason="requires debug ranges"):
    return _skip("CPython-internal (debug ranges)")


def skip_if_broken_multiprocessing_synchronize():
    raise unittest.SkipTest("multiprocessing is not provided by the shim")


def skip_if_buggy_ucrt_strfptime(func):
    return func


def skip_if_pgo_task(func):
    return func


def skip_on_s390x(func):
    return func


def skip_emscripten_stack_overflow():
    return lambda f: f


def skip_wasi_stack_overflow():
    return lambda f: f


def darwin_malloc_err_warning(test_name):
    return None


def linked_to_musl():
    return False


def check_sanitizer(*, address=False, memory=False, ub=False, thread=False, function=True):
    return False


def skip_if_sanitizer(reason=None, **kw):
    return lambda f: f


# --- CPython implementation details ----------------------------------------------------------------------

def check_impl_detail(**guards):
    """True when the running implementation matches the guards (cpython=True by default)."""
    if not guards:
        guards = {"cpython": True}
    default = not any(guards.values())
    return guards.get(sys.implementation.name, default)


def impl_detail(msg=None, **guards):
    if check_impl_detail(**guards):
        return lambda f: f
    return _skip(msg or "implementation detail not available on " + sys.implementation.name)


cpython_only = _skip("CPython-internal (cpython_only): skipped by the test.support shim")


def refcount_test(func):
    return _skip("CPython-internal (refcount_test)")(func)


def bigmemtest(size, memuse, dry_run=True):
    return _skip("bigmemtest: big-memory runs are not provided by the shim")


def bigaddrspacetest(func):
    return _skip("bigaddrspacetest: not provided by the shim")(func)


def calcobjsize(fmt):
    _internal("calcobjsize")


def calcvobjsize(fmt):
    _internal("calcvobjsize")


def check_sizeof(test, o, size):
    _internal("check_sizeof")


def get_c_recursion_limit():
    _internal("C recursion limit")


def exceeds_recursion_limit():
    return 150000


def run_in_subinterp(code):
    _internal("sub-interpreters")


def run_in_subinterp_with_config(code, *, own_gil=None, **config):
    _internal("sub-interpreters")


class _NoOpContext:
    """A no-op that works as a context manager and as a decorator."""

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def __call__(self, func):
        return func


def suppress_immortalization(suppress=True):
    if callable(suppress):
        return suppress
    return _NoOpContext()


def no_tracing(func):
    @functools.wraps(func)
    def wrapper(*args, **kw):
        gettrace = getattr(sys, "gettrace", None)
        settrace = getattr(sys, "settrace", None)
        original = gettrace() if gettrace else None
        try:
            if settrace:
                settrace(None)
            return func(*args, **kw)
        finally:
            if settrace:
                settrace(original)
    return wrapper


def _has_docstrings():
    def f():
        """Docstring."""
    return bool(f.__doc__)


HAVE_PY_DOCSTRINGS = _has_docstrings()
MISSING_C_DOCSTRINGS = not bool(getattr(len, "__doc__", None))
HAVE_DOCSTRINGS = HAVE_PY_DOCSTRINGS and not MISSING_C_DOCSTRINGS
requires_docstrings = unittest.skipUnless(HAVE_DOCSTRINGS, "test requires docstrings")


def gc_collect():
    try:
        import gc
    except ImportError:
        return
    for _ in range(3):
        gc.collect()


@contextlib.contextmanager
def disable_gc():
    import gc
    enabled = gc.isenabled()
    gc.disable()
    try:
        yield
    finally:
        if enabled:
            gc.enable()


@contextlib.contextmanager
def infinite_recursion(max_depth=None):
    if max_depth is None:
        max_depth = 1000
    original = sys.getrecursionlimit()
    try:
        sys.setrecursionlimit(max_depth)
        yield
    finally:
        sys.setrecursionlimit(original)


def setswitchinterval(interval):
    setter = getattr(sys, "setswitchinterval", None)
    if setter is not None:
        setter(interval)


@contextlib.contextmanager
def adjust_int_max_str_digits(max_digits):
    getter = getattr(sys, "get_int_max_str_digits", None)
    setter = getattr(sys, "set_int_max_str_digits", None)
    if getter is None or setter is None:
        yield
        return
    current = getter()
    try:
        setter(max_digits)
        yield
    finally:
        setter(current)


class SuppressCrashReport:
    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False


def optim_args_from_interpreter_flags():
    return []


def args_from_interpreter_flags():
    return []


# --- comparison helpers -------------------------------------------------------------------------------

class _AlwaysEq:
    def __eq__(self, other):
        return True

    def __ne__(self, other):
        return False

    __hash__ = None


class _NeverEq:
    def __eq__(self, other):
        return False

    def __ne__(self, other):
        return True

    def __hash__(self):
        return 1


class _Largest:
    def __eq__(self, other):
        return isinstance(other, _Largest)

    def __lt__(self, other):
        return False

    def __le__(self, other):
        return isinstance(other, _Largest)

    def __gt__(self, other):
        return not isinstance(other, _Largest)

    def __ge__(self, other):
        return True

    def __hash__(self):
        return 2


class _Smallest:
    def __eq__(self, other):
        return isinstance(other, _Smallest)

    def __lt__(self, other):
        return not isinstance(other, _Smallest)

    def __le__(self, other):
        return True

    def __gt__(self, other):
        return False

    def __ge__(self, other):
        return isinstance(other, _Smallest)

    def __hash__(self):
        return 3


ALWAYS_EQ = _AlwaysEq()
NEVER_EQ = _NeverEq()
LARGEST = _Largest()
SMALLEST = _Smallest()


class Matcher:
    """Match a dict of record attributes against keyword criteria (strings match by substring)."""

    _partial_matches = ("msg", "message")

    def matches(self, d, **kwargs):
        for key, want in kwargs.items():
            have = d.get(key)
            if not self.match_value(key, have, want):
                return False
        return True

    def match_value(self, key, have, want):
        if type(have) is not type(want):
            return False
        if isinstance(want, str) and key in self._partial_matches:
            return want in have
        return have == want


class BrokenIter:
    """An iterator that raises ZeroDivisionError from __init__, __next__ or __iter__ on request."""

    def __init__(self, init_raises=False, next_raises=False, iter_raises=False):
        if init_raises:
            1 / 0
        self.next_raises = next_raises
        self.iter_raises = iter_raises

    def __next__(self):
        if self.next_raises:
            1 / 0

    def __iter__(self):
        if self.iter_raises:
            1 / 0
        return self


# --- files ---------------------------------------------------------------------------------------------

def findfile(filename, subdir=None):
    if os.path.isabs(filename):
        return filename
    if subdir is not None:
        filename = os.path.join(subdir, filename)
    for base in [TEST_HOME_DIR] + list(sys.path):
        candidate = os.path.join(base, filename)
        if os.path.exists(candidate):
            return candidate
    return filename


def open_urlresource(url, *args, **kw):
    requires("urlfetch")


def load_package_tests(pkg_dir, loader, standard_tests, pattern):
    if pattern is None:
        pattern = "test*"
    found = loader.discover(start_dir=pkg_dir, top_level_dir=STDLIB_DIR, pattern=pattern)
    standard_tests.addTests(found)
    return standard_tests


def get_attribute(obj, name):
    try:
        return getattr(obj, name)
    except AttributeError:
        raise unittest.SkipTest("object %r has no attribute %r" % (obj, name))


# --- capturing and swapping ------------------------------------------------------------------------------

@contextlib.contextmanager
def captured_output(stream_name):
    import io
    original = getattr(sys, stream_name)
    setattr(sys, stream_name, io.StringIO())
    try:
        yield getattr(sys, stream_name)
    finally:
        setattr(sys, stream_name, original)


def captured_stdout():
    return captured_output("stdout")


def captured_stderr():
    return captured_output("stderr")


def captured_stdin():
    return captured_output("stdin")


@contextlib.contextmanager
def swap_attr(obj, attr, new_val):
    if hasattr(obj, attr):
        real_val = getattr(obj, attr)
        setattr(obj, attr, new_val)
        try:
            yield real_val
        finally:
            setattr(obj, attr, real_val)
    else:
        setattr(obj, attr, new_val)
        try:
            yield None
        finally:
            if hasattr(obj, attr):
                delattr(obj, attr)


@contextlib.contextmanager
def swap_item(obj, item, new_val):
    if item in obj:
        real_val = obj[item]
        obj[item] = new_val
        try:
            yield real_val
        finally:
            obj[item] = real_val
    else:
        obj[item] = new_val
        try:
            yield None
        finally:
            if item in obj:
                del obj[item]


def patch(test_instance, object_to_patch, attr_name, new_value):
    missing = object()
    old = getattr(object_to_patch, attr_name, missing)
    if old is missing:
        test_instance.addCleanup(delattr, object_to_patch, attr_name)
    else:
        test_instance.addCleanup(setattr, object_to_patch, attr_name, old)
    setattr(object_to_patch, attr_name, new_value)


@contextlib.contextmanager
def catch_unraisable_exception():
    class _Catcher:
        unraisable = None
    catcher = _Catcher()
    original = getattr(sys, "unraisablehook", None)

    def hook(unraisable):
        catcher.unraisable = unraisable
    sys.unraisablehook = hook
    try:
        yield catcher
    finally:
        catcher.unraisable = None
        if original is None:
            del sys.unraisablehook
        else:
            sys.unraisablehook = original


_COLOR_VARS = ("FORCE_COLOR", "PYTHON_COLORS", "NO_COLOR")


@contextlib.contextmanager
def _no_color_env():
    saved = {k: os.environ.get(k) for k in _COLOR_VARS}
    os.environ.pop("FORCE_COLOR", None)
    os.environ.pop("PYTHON_COLORS", None)
    os.environ["NO_COLOR"] = "1"
    try:
        yield
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v


def force_not_colorized(func):
    @functools.wraps(func)
    def wrapper(*args, **kw):
        with _no_color_env():
            return func(*args, **kw)
    return wrapper


def force_not_colorized_test_class(cls):
    original = cls.__dict__.get("setUpClass")

    def setUpClass(klass):
        manager = _no_color_env()
        manager.__enter__()
        klass.addClassCleanup(manager.__exit__, None, None, None)
        if original is not None:
            original.__func__(klass)
        else:
            super(cls, klass).setUpClass()
    cls.setUpClass = classmethod(setUpClass)
    return cls


# --- locale and time zone --------------------------------------------------------------------------------

class _LocaleContext:
    """Set the first available locale of LOCALES for CATSTR; usable as a context manager or a decorator."""

    def __init__(self, catstr, locales):
        self.catstr = catstr
        self.locales = locales

    def __enter__(self):
        import locale
        self.category = getattr(locale, self.catstr)
        self.original = locale.setlocale(self.category)
        for loc in self.locales:
            try:
                locale.setlocale(self.category, loc)
                return self
            except Exception:
                pass
        if self.locales:
            raise unittest.SkipTest("no locale of %r is available" % (self.locales,))
        return self

    def __exit__(self, *exc):
        import locale
        locale.setlocale(self.category, self.original)
        return False

    def __call__(self, func):
        catstr, locales = self.catstr, self.locales

        @functools.wraps(func)
        def wrapper(*args, **kw):
            with _LocaleContext(catstr, locales):
                return func(*args, **kw)
        return wrapper


def run_with_locale(catstr, *locales):
    return _LocaleContext(catstr, locales)


def run_with_locales(catstr, *locales):
    def decorator(func):
        @functools.wraps(func)
        def wrapper(self, *args, **kw):
            import locale
            category = getattr(locale, catstr)
            original = locale.setlocale(category)
            ran = False
            try:
                for loc in locales:
                    try:
                        locale.setlocale(category, loc)
                    except Exception:
                        continue
                    ran = True
                    with self.subTest(locale=loc):
                        func(self, *args, **kw)
            finally:
                locale.setlocale(category, original)
            if not ran:
                raise unittest.SkipTest("no locale of %r is available" % (locales,))
        return wrapper
    return decorator


def run_with_tz(tz):
    def decorator(func):
        @functools.wraps(func)
        def wrapper(*args, **kw):
            if not hasattr(time, "tzset"):
                raise unittest.SkipTest("time.tzset is required")
            original = os.environ.get("TZ")
            os.environ["TZ"] = tz
            time.tzset()
            try:
                return func(*args, **kw)
            finally:
                if original is None:
                    del os.environ["TZ"]
                else:
                    os.environ["TZ"] = original
                time.tzset()
        return wrapper
    return decorator


# --- timing and processes ----------------------------------------------------------------------------------

def busy_retry(timeout, err_msg=None, *, error=True):
    start = time.monotonic()
    deadline = start + timeout
    while True:
        yield
        if time.monotonic() >= deadline:
            break
    if error:
        raise AssertionError("timeout (%.1f seconds)%s" % (timeout, ": " + err_msg if err_msg else ""))


def sleeping_retry(timeout, err_msg=None, *, init_delay=0.010, max_delay=1.0, error=True):
    delay = init_delay
    for _ in busy_retry(timeout, err_msg, error=error):
        yield
        time.sleep(delay)
        delay = min(delay * 2, max_delay)


class CPUStopwatch:
    def __enter__(self):
        self.context = None
        self.seconds = 0.0
        self.clock_info = None
        self._start = time.process_time()
        return self

    def __exit__(self, *exc):
        self.seconds = time.process_time() - self._start
        return False


def wait_process(pid, *, exitcode, timeout=None):
    if timeout is None:
        timeout = SHORT_TIMEOUT
    deadline = time.monotonic() + timeout
    while True:
        done, status = os.waitpid(pid, os.WNOHANG)
        if done:
            break
        if time.monotonic() > deadline:
            os.kill(pid, 9)
            os.waitpid(pid, 0)
            raise AssertionError("process %s did not finish within %.1f seconds" % (pid, timeout))
        time.sleep(0.01)
    code = os.waitstatus_to_exitcode(status)
    if code != exitcode:
        raise AssertionError("process %s exited with code %s, expected %s" % (pid, code, exitcode))


def reap_children():
    pass


def maybe_get_event_loop_policy():
    """The event loop policy if one was set, else None (never creates the default policy)."""
    import asyncio.events
    return getattr(asyncio.events, "_event_loop_policy", None)


# --- running tests -----------------------------------------------------------------------------------------

def run_unittest(*classes):
    loader = unittest.TestLoader()
    suite = unittest.TestSuite()
    for cls in classes:
        if isinstance(cls, str):
            suite.addTest(loader.loadTestsFromModule(sys.modules[cls]))
        elif isinstance(cls, (unittest.TestSuite, unittest.TestCase)):
            suite.addTest(cls)
        else:
            suite.addTest(loader.loadTestsFromTestCase(cls))
    result = unittest.TextTestRunner(verbosity=verbose).run(suite)
    if not result.wasSuccessful():
        raise TestFailed("%d failures, %d errors" % (len(result.failures), len(result.errors)))
    return result


def check__all__(test_case, module, name_of_module=None, extra=(), not_exported=()):
    if name_of_module is None:
        name_of_module = (module.__name__,)
    elif isinstance(name_of_module, str):
        name_of_module = (name_of_module,)
    expected = set(extra)
    for name in dir(module):
        if name.startswith("_") or name in not_exported:
            continue
        obj = getattr(module, name)
        if hasattr(obj, "__module__"):
            if obj.__module__ in name_of_module:
                expected.add(name)
        elif not isinstance(obj, type(sys)):
            expected.add(name)
    test_case.assertCountEqual(module.__all__, expected)


def check_disallow_instantiation(testcase, tp, *args, **kwds):
    testcase.assertRaises(TypeError, tp, *args, **kwds)


def subTests(arg_names, arg_values, *, _do_cleanups=False):
    if isinstance(arg_names, str):
        arg_names = [name.strip() for name in arg_names.split(",") if name.strip()]
    single = len(arg_names) == 1

    def decorator(func):
        @functools.wraps(func)
        def wrapper(self, *args, **kwargs):
            for values in arg_values:
                if single:
                    values = (values,)
                params = dict(zip(arg_names, values))
                with self.subTest(**params):
                    func(self, *args, **kwargs, **params)
                if _do_cleanups:
                    self.doCleanups()
        return wrapper
    return decorator


def check_syntax_error(testcase, statement, errtext="", *, lineno=None, offset=None):
    with testcase.assertRaisesRegex(SyntaxError, errtext) as cm:
        compile(statement, "<test string>", "exec")
    if lineno is not None:
        testcase.assertEqual(cm.exception.lineno, lineno)
    if offset is not None:
        testcase.assertEqual(cm.exception.offset, offset)


def check_free_after_iterating(test, iter, cls, args=()):
    _internal("check_free_after_iterating")


def cpython_internal(what):
    """Raise SkipTest for a CPython-internal facility (helper for the shim's own modules)."""
    _internal(what)
