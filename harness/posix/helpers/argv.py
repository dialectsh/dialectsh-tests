#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Prints sys.argv[1:] formatted like Python 2's repr() of a list of byte strings,
# which is what the Oils spec tests expect.
import os, sys


def r(b):
    q = "'"
    if b"'" in b and b'"' not in b:
        q = '"'
    out = []
    for c in b:
        ch = chr(c)
        if ch == q or ch == '\\':
            out.append('\\' + ch)
        elif ch == '\n':
            out.append('\\n')
        elif ch == '\r':
            out.append('\\r')
        elif ch == '\t':
            out.append('\\t')
        elif 32 <= c < 127:
            out.append(ch)
        else:
            out.append('\\x%02x' % c)
    return q + ''.join(out) + q


sys.stdout.write('[' + ', '.join(r(os.fsencode(a)) for a in sys.argv[1:]) + ']\n')
