# SPDX-License-Identifier: MIT
"""The deprecated smtpd server is not provided by the shim; tests that start one skip."""
import unittest


class SMTPServer:
    def __init__(self, *args, **kwargs):
        raise unittest.SkipTest("smtpd is not provided by the test.support shim")


class SMTPChannel:
    def __init__(self, *args, **kwargs):
        raise unittest.SkipTest("smtpd is not provided by the test.support shim")
