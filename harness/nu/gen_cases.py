#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Record independent nu probes, excluding the production-only manual dialectsh cases."""
import pathlib,sys,os
root=pathlib.Path(__file__).resolve().parents[2]
os.execv(sys.executable,[sys.executable,'-I',str(root/'harness/run.py'),'--record','--suite','nu-cases','--dsh',sys.executable]+sys.argv[1:])
