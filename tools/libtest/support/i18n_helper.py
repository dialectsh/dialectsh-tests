# SPDX-License-Identifier: MIT
"""Translation snapshot checks need CPython's Tools/i18n, which the shim does not have: they skip."""
import unittest


class TestTranslationsBase(unittest.TestCase):
    def assertMsgidsEqual(self, module):
        raise unittest.SkipTest("translation snapshots (Tools/i18n) are not provided by the test.support shim")


def update_translation_snapshots(module):
    raise unittest.SkipTest("translation snapshots (Tools/i18n) are not provided by the test.support shim")
