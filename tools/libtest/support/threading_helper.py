# SPDX-License-Identifier: MIT
"""Thread helpers for the test.support shim (see __init__.py)."""
import contextlib
import functools
import sys
import time
import unittest


def threading_setup():
    import threading
    return (threading.active_count(),)


def threading_cleanup(*original_values):
    pass


def reap_threads(func):
    @functools.wraps(func)
    def wrapper(*args):
        key = threading_setup()
        try:
            return func(*args)
        finally:
            threading_cleanup(*key)
    return wrapper


@contextlib.contextmanager
def wait_threads_exit(timeout=None):
    yield


def join_thread(thread, timeout=None):
    if timeout is None:
        timeout = 300.0
    thread.join(timeout)
    if thread.is_alive():
        raise AssertionError("failed to join the thread in %.1f seconds" % timeout)


@contextlib.contextmanager
def start_threads(threads, unlock=None):
    threads = list(threads)
    started = []
    try:
        for t in threads:
            t.start()
            started.append(t)
        yield
    finally:
        try:
            if unlock:
                unlock()
            for t in started:
                t.join(300.0)
        finally:
            alive = [t for t in started if t.is_alive()]
            if alive:
                raise AssertionError("unable to join %d threads" % len(alive))


class catch_threading_exception:
    """Capture an exception raised in a thread through threading.excepthook."""

    def __init__(self):
        self.exc_type = None
        self.exc_value = None
        self.exc_traceback = None
        self.thread = None
        self._old_hook = None

    def _hook(self, args):
        self.exc_type = args.exc_type
        self.exc_value = args.exc_value
        self.exc_traceback = args.exc_traceback
        self.thread = args.thread

    def __enter__(self):
        import threading
        self._old_hook = threading.excepthook
        threading.excepthook = self._hook
        return self

    def __exit__(self, *exc):
        import threading
        threading.excepthook = self._old_hook
        self.exc_type = self.exc_value = self.exc_traceback = self.thread = None
        return False


def _can_start_thread():
    try:
        import threading
    except ImportError:
        return False
    return True


can_start_thread = _can_start_thread()


def requires_working_threading(*, module=False):
    msg = "requires threading support"
    if module:
        if not can_start_thread:
            raise unittest.SkipTest(msg)
        return None
    return unittest.skipUnless(can_start_thread, msg)
