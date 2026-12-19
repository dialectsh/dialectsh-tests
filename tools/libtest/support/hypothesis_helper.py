# SPDX-License-Identifier: MIT
"""Hypothesis is not available to the shim: property tests decorated with hypothesis.given skip."""
import unittest


class _Strategy:
    def __call__(self, *args, **kwargs):
        return self

    def __getattr__(self, name):
        return self


class _Hypothesis:
    strategies = _Strategy()

    @staticmethod
    def given(*args, **kwargs):
        return unittest.skip("hypothesis is not available to the test.support shim")

    @staticmethod
    def example(*args, **kwargs):
        return lambda f: f

    @staticmethod
    def settings(*args, **kwargs):
        return lambda f: f

    @staticmethod
    def assume(condition):
        return True

    def __getattr__(self, name):
        return _Strategy()


hypothesis = _Hypothesis()
