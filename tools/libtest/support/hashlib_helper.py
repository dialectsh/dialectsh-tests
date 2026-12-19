# SPDX-License-Identifier: MIT
"""hashlib helpers for the test.support shim (see __init__.py)."""
import functools
import unittest


def requires_hashdigest(digestname, openssl=None, usedforsecurity=True):
    """Skip the test (or class) when hashlib cannot construct DIGESTNAME."""
    def available():
        try:
            import hashlib
            hashlib.new(digestname, usedforsecurity=usedforsecurity)
        except Exception:
            return False
        return True

    def decorator(func_or_class):
        if isinstance(func_or_class, type):
            if not available():
                return unittest.skip("hash digest %r is not available" % digestname)(func_or_class)
            return func_or_class

        @functools.wraps(func_or_class)
        def wrapper(*args, **kwargs):
            if not available():
                raise unittest.SkipTest("hash digest %r is not available" % digestname)
            return func_or_class(*args, **kwargs)
        return wrapper
    return decorator
