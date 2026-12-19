# SPDX-License-Identifier: MIT
"""The deprecated asyncore loop is not provided by the shim; tests that start one skip."""
import unittest

socket_map = {}


def _skip(*args, **kwargs):
    raise unittest.SkipTest("asyncore is not provided by the test.support shim")


loop = _skip


def close_all(map=None, ignore_all=False):
    pass


class dispatcher:
    def __init__(self, *args, **kwargs):
        _skip()


class dispatcher_with_send(dispatcher):
    pass
