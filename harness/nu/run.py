#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Compatibility entry point; reference observations live under golden/nu-cases."""
import os,pathlib,sys
root=pathlib.Path(__file__).resolve().parents[2]
args=sys.argv[1:]
if '--dsh' not in args:args+=['--dsh',os.environ.get('DSH',str(root/'.tmp/frontends/dialectsh'))]
os.execv(sys.executable,[sys.executable,'-I',str(root/'harness/run.py'),'--golden','--suite','nu-cases']+args)
