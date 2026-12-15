#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import sys
a = sys.argv
print(a[1] if len(a) > 1 else 'STDOUT')
print(a[2] if len(a) > 2 else 'STDERR', file=sys.stderr)
sys.exit(int(a[3]) if len(a) > 3 else 0)
