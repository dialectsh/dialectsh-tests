#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import os, sys
for arg in sys.argv[1:]:
    fd = int(arg)
    try:
        data = os.read(fd, 1024)
    except OSError as e:
        print('FATAL: Error reading from fd %d: %s' % (fd, e), file=sys.stderr)
        sys.exit(1)
    sys.stdout.flush()
    os.write(1, ('%d: ' % fd).encode() + data)
