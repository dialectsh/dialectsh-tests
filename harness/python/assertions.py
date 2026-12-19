# SPDX-License-Identifier: MIT
# Implements only the assertion forms used in the reviewed selection.
class Raises:
    def __init__(self, case, expected):
        self.case = case
        self.expected = expected

    def __enter__(self):
        return self

    def __exit__(self, kind, value, tb):
        if kind is None:
            raise AssertionError("exception missing")
        if not issubclass(kind, self.expected):
            return False
        self.exception = value
        self.case.checked += 1
        return True


class Assertions:
    checked = 0

    def check(self, condition):
        if not condition:
            raise AssertionError("condition failed")
        self.checked += 1

    def assertEqual(self, a, b, msg=None):
        self.check(a == b)

    def assertIsNone(self, value):
        self.check(value is None)

    def assertNotEqual(self, a, b):
        self.check(a != b)

    def assertIs(self, a, b):
        self.check(a is b)

    def assertIsNot(self, a, b):
        self.check(a is not b)

    def assertTrue(self, value):
        self.check(value)

    def assertFalse(self, value):
        self.check(not value)

    def assertGreaterEqual(self, a, b):
        self.check(a >= b)

    def assertIn(self, a, b):
        self.check(a in b)

    def assertNotIn(self, a, b):
        self.check(a not in b)

    def assertIsInstance(self, a, b):
        self.check(isinstance(a, b))

    def assertNotIsInstance(self, a, b):
        self.check(not isinstance(a, b))

    def assertRaises(self, expected, *args):
        if not args:
            return Raises(self, expected)
        with Raises(self, expected):
            args[0](*args[1:])

    def fail(self, message):
        raise AssertionError(message)
