#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
import os
d = '/proc/self/fd/'
for fd in os.listdir(d):
    try:
        print('%s %s' % (fd, os.readlink(d + fd)))
    except OSError as e:
        print('%s %s' % (fd, e))
