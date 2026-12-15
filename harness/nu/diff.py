#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Differential test of the nu frontend against real nushell, both run live on diff.src.

Each case runs in a fresh temp dir under real nu and under `dsh --dialect nu`. It passes when
stdout and the exit status are equal and both or neither report an error on stderr (nu's
warnings, such as deprecations, do not count; error wording is not compared).

A case that fails under dsh with an `unsupported:` message while nu succeeds is counted as
"loud": a known gap that refuses clearly. Any other difference is a "silent" failure.

Case file (diff.src): `#feature` starts a group, `@@` separates cases. Directives at the top of
a case: `#:file ARGS...` writes the case to s.nu and runs it as a script with ARGS (split on
spaces).

usage: diff.py [-v] [-s] [-e] [-f feature] [-i id] [--src FILE] [--nu PATH] [--dsh PATH] [-j N]
  -v  print every failure; -s print only silent failures; -e list cases where real nu errors
"""
import json, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
def opt(n, d=None):
    return args[args.index(n) + 1] if n in args else d
NU = opt("--nu", os.environ.get("NU", "/opt/bin/nu"))
DSH = os.path.abspath(opt("--dsh", os.environ.get("DSH", os.path.join(HERE, "../../build/dsh"))))
JOBS = int(opt("-j", "6"))
verbose, silent_only, nu_errors = "-v" in args, "-s" in args, "-e" in args
only_f, only_i = opt("-f"), opt("-i")

def parse(path):
    feat, cases, cur = None, [], []
    def flush():
        nonlocal cur
        src = "\n".join(cur).strip("\n")
        if src and feat: cases.append((feat, src))
        cur = []
    for line in open(path, encoding="utf8").read().split("\n"):
        if line.startswith("#") and not line.startswith("#:") and line[1:2].isalpha() and " " not in line:
            flush(); feat = line[1:]; continue
        if line == "@@": flush(); continue
        cur.append(line)
    flush()
    return cases

def split_case(src):
    lines, opts = src.split("\n"), {}
    while lines and lines[0].startswith("#:"):
        k, _, v = lines.pop(0)[2:].partition(" ")
        opts[k] = v
    return "\n".join(lines), opts

def is_error(err):
    # nu prints warnings (deprecations) on stderr with rc 0; only errors count
    return any(l.startswith("Error") or "unsupported" in l for l in err.split("\n")) or (err.strip() != "" and "Warning:" not in err)

def run(argv, src, opts):
    with tempfile.TemporaryDirectory() as d:
        env = {"HOME": d, "PATH": "/usr/bin:/bin", "TZ": "UTC", "LC_ALL": "C.UTF-8",
               "XDG_CONFIG_HOME": d + "/.config", "XDG_DATA_HOME": d + "/.data",
               "XDG_CACHE_HOME": os.environ.get("XDG_CACHE_HOME", d + "/.cache"), "NU_DIFF": "1"}
        if "DSH_LIB" in os.environ: env["DSH_LIB"] = os.environ["DSH_LIB"]
        if "file" in opts:
            with open(os.path.join(d, "s.nu"), "w", encoding="utf8") as f: f.write(src + "\n")
            cmd = argv + ["s.nu"] + opts["file"].split()
        else:
            cmd = argv + ["-c"] + (["--"] if src.startswith("-") else []) + [src]
        try:
            p = subprocess.run(cmd, cwd=d, env=env, input=b"", capture_output=True, timeout=30)
            return p.stdout.decode("utf8", "surrogateescape"), p.returncode, p.stderr.decode("utf8", "replace")
        except subprocess.TimeoutExpired:
            return "", -999, "TIMEOUT"

def one(i_case):
    i, (feat, raw) = i_case
    src, opts = split_case(raw)
    n = run([NU, "-n"], src, opts)
    o = run([DSH, "--dialect", "nu"], src, opts)
    # a timeout on either side is its own kind and fails the run: two timeouts are equal tuples, never a pass
    if n[1] == -999 or o[1] == -999: kind = "timeout"
    elif n[0] == o[0] and n[1] == o[1] and is_error(n[2]) == is_error(o[2]): kind = "pass"
    elif o[1] != 0 and "unsupported" in o[2] and n[1] == 0: kind = "loud"
    else: kind = "silent"
    return i, feat, raw, kind, n, o

cases = list(enumerate(parse(opt("--src", os.path.join(HERE, "diff.src")))))
cases = [c for c in cases if (not only_f or c[1][0] == only_f) and (not only_i or str(c[0]) == only_i)]
with ThreadPoolExecutor(JOBS) as ex:
    res = list(ex.map(one, cases))
stat, tot = {}, {"pass": 0, "loud": 0, "silent": 0, "timeout": 0}
for i, feat, raw, kind, n, o in res:
    s = stat.setdefault(feat, {"pass": 0, "loud": 0, "silent": 0, "timeout": 0}); s[kind] += 1; tot[kind] += 1
print("%-12s %5s %5s %6s %7s" % ("feature", "pass", "loud", "silent", "timeout"))
for f, s in stat.items(): print("%-12s %5d %5d %6d %7d  /%d" % (f, s["pass"], s["loud"], s["silent"], s["timeout"], sum(s.values())))
print("%-12s %5d %5d %6d %7d  /%d" % ("TOTAL", tot["pass"], tot["loud"], tot["silent"], tot["timeout"], len(res)))
if verbose or silent_only:
    for i, feat, raw, kind, n, o in res:
        if kind == "pass" or (silent_only and kind not in ("silent", "timeout")): continue
        print("---- %s #%d [%s]\n%s\n  nu  rc=%d %r err=%r\n  dsh rc=%d %r err=%r" % (kind.upper(), i, feat, raw,
              n[1], n[0][:300], n[2][:120], o[1], o[0][:300], o[2][:160]))
if nu_errors:
    for i, feat, raw, kind, n, o in res:
        if n[1] != 0 or is_error(n[2]):
            print("NUERR #%d %s rc=%d %r :: %s" % (i, kind, n[1], raw[:100], n[2].replace("\n", " ")[:160]))
# no case run (a filter that matched nothing, an empty source) is a failure too, not a clean run
sys.exit(0 if tot["silent"] == 0 and tot["timeout"] == 0 and len(res) > 0 else 1)
