# SPDX-License-Identifier: MIT
"""Socket helpers for the test.support shim (see __init__.py). No test here needs the network resource."""
import os
import unittest

HOST = "localhost"
HOSTv4 = "127.0.0.1"
HOSTv6 = "::1"


def _ipv6_enabled():
    try:
        import socket
        if not socket.has_ipv6:
            return False
        with socket.socket(socket.AF_INET6, socket.SOCK_STREAM) as s:
            s.bind((HOSTv6, 0))
        return True
    except Exception:
        return False


IPV6_ENABLED = _ipv6_enabled()


def create_unix_domain_name():
    return "@test_%d_sock" % os.getpid()


def find_unused_port(*args, **kwargs):
    raise unittest.SkipTest("socket port helpers are not provided by the test.support shim")


bind_port = find_unused_port


def skip_unless_bind_unix_socket(test):
    return unittest.skip("unix socket probing is not provided by the test.support shim")(test)


def transient_internet(*args, **kwargs):
    raise unittest.SkipTest("network resource is not enabled")
