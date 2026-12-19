# SPDX-License-Identifier: MIT
"""Logging helpers for the test.support shim (see __init__.py)."""
import logging


class TestHandler(logging.Handler):
    """Buffer every record's attribute dict and answer matches() through a Matcher."""

    def __init__(self, matcher):
        logging.Handler.__init__(self)
        self.matcher = matcher
        self.buffer = []

    def shouldFlush(self, record):
        return False

    def flush(self):
        self.buffer = []

    def emit(self, record):
        self.format(record)
        self.buffer.append(record.__dict__)

    def matches(self, **kwargs):
        for d in self.buffer:
            if self.matcher.matches(d, **kwargs):
                return True
        return False
