#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import os, sys
for name in sys.argv[1:]:
    v = os.environ.get(name)
    sys.stdout.write('%s\n' % v)
