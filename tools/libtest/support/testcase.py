# SPDX-License-Identifier: MIT
"""Extra assertions for the test.support shim (see __init__.py)."""


class ExtraAssertions:
    def assertIsSubclass(self, cls, superclass, msg=None):
        if issubclass(cls, superclass):
            return
        self.fail(self._formatMessage(msg, "%r is not a subclass of %r" % (cls, superclass)))

    def assertNotIsSubclass(self, cls, superclass, msg=None):
        if not issubclass(cls, superclass):
            return
        self.fail(self._formatMessage(msg, "%r is a subclass of %r" % (cls, superclass)))

    def assertHasAttr(self, obj, name, msg=None):
        if not hasattr(obj, name):
            self.fail(self._formatMessage(msg, "%r has no attribute %r" % (obj, name)))

    def assertNotHasAttr(self, obj, name, msg=None):
        if hasattr(obj, name):
            self.fail(self._formatMessage(msg, "%r has unexpected attribute %r" % (obj, name)))

    def assertStartsWith(self, s, prefix, msg=None):
        if not s.startswith(prefix):
            self.fail(self._formatMessage(msg, "%r doesn't start with %r" % (s, prefix)))

    def assertNotStartsWith(self, s, prefix, msg=None):
        if s.startswith(prefix):
            self.fail(self._formatMessage(msg, "%r starts with %r" % (s, prefix)))

    def assertEndsWith(self, s, suffix, msg=None):
        if not s.endswith(suffix):
            self.fail(self._formatMessage(msg, "%r doesn't end with %r" % (s, suffix)))

    def assertNotEndsWith(self, s, suffix, msg=None):
        if s.endswith(suffix):
            self.fail(self._formatMessage(msg, "%r ends with %r" % (s, suffix)))
