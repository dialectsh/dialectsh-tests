#!/usr/bin/env python3 -I
# SPDX-License-Identifier: MIT
"""Run the vendored nu conformance suite (t/nu/conformance, nu 0.117.0) against dialectsh-nu, or against real nu.

usage: conf.py [-j N] [-f CHAPTER] [-i TEXT] [-v] [--update] [--nu PATH] [--dsh PATH] [--timeout S] [--json FILE]

Each test runs as the suite's own run.nu runs it (`NU --no-config-file --error-style plain TEST.nu`, or
`nu-check --debug` for `expect: parses`), in a fresh temporary directory with its fixtures (`TEST.files/`), a throwaway
HOME, NO_COLOR=1, stdin from /dev/null, a timeout and the memory and process limits of the shared host. It is judged
as run.nu judges it (stdout, exit code, the first `Error: nu::...` code against `expect:` and `error:`), then put in
a class:

  pass                 run.nu would pass it, and nothing was refused
  wrong-output         an `output` test ran without an error and printed something else (silent: the worst)
  accepts-invalid      an error test ran without an error (silent)
  wrong-code-or-phase  an error test failed, but with another error code or kind, or without a code
  unsupported          dialectsh-nu refused something (`unsupported: ...`); a failure even when the code matched
  other-loud           a valid program failed with an error
  harness              the test timed out or could not be run

Pending tests (`status: pending`) and tests not for linux are skipped. t/nu/conf-expected.txt lists every active
test that does not pass, as `<path under tests/> <class>`, sorted. The run exits 1 when any test's class differs from
the file (a test that passes now is reported too: run again with --update to record it), or when the number of
wrong-output tests rises above the file's. --update rewrites the file's lines for the tests that ran.

--nu PATH runs real nu instead (the baseline; every active test must pass, the file is not read). --dsh PATH names the
dialectsh binary (default $DSH, else build/dsh); the dialectsh-nu beside it runs the tests. -f runs one chapter (the
directory under tests/), -i the tests whose id contains TEXT. -v lists every test that does not pass, with why.
"""
import json, os, re, resource, shutil, signal, subprocess, sys, tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
SUITE = os.path.join(HERE, "../../nu-conformance")
EXPECTED = os.path.join(HERE, "conf-expected.txt")
CLASSES = ["pass", "wrong-output", "accepts-invalid", "wrong-code-or-phase", "unsupported", "other-loud", "harness"]

args = sys.argv[1:]
def opt(n, d=None):
    if n not in args: return d
    i = args.index(n)
    if i + 1 >= len(args): sys.exit("conf.py: %s needs a value" % n)
    return args[i + 1]
verbose, update = "-v" in args, "--update" in args
jobs = int(opt("-j", "4"))
timeout = float(opt("--timeout", "30"))
chapter, only = opt("-f"), opt("-i")
realnu = opt("--nu")
if realnu:
    BIN = realnu
else:
    dsh = opt("--dsh", os.environ.get("DSH", os.path.join(HERE, "../../.tmp/frontends/dsh")))
    BIN = os.path.join(os.path.dirname(os.path.abspath(dsh)), "nu")
if not os.access(BIN, os.X_OK): sys.exit("conf.py: %s is not an executable" % BIN)

def header(path):
    """The test's header as lib/test-format.nu reads it: fields, rules, the expected block."""
    raw = open(path, "rb").read()
    if raw.startswith(b"\xef\xbb\xbf"): raw = raw[3:]
    h = {"rule": []}; exp = []; block = "before"
    for line in raw.decode("utf-8", "replace").split("\n"):
        line = line.rstrip("\r")
        if not line.startswith("#"): break
        body = re.sub(r"^# ?", "", line)
        if body == "---":
            block = "inside" if block == "before" else "after"; continue
        if block == "inside": exp.append(body); continue
        m = re.match(r"^([a-z-]+):\s*(.*)$", body)
        if not m: continue
        if m.group(1) == "rule": h["rule"].append(m.group(2).strip())
        else: h[m.group(1)] = m.group(2).strip()
    h["expected"] = "\n".join(exp)
    return h

def platforms(h):
    raw = h.get("platforms", "all").strip()
    return ["linux", "macos", "windows"] if raw == "all" else [p.strip() for p in raw.split(",") if p.strip()]

def norm(s): return re.sub(r"\n+$", "", s.replace("\r\n", "\n"))

def limits():
    resource.setrlimit(resource.RLIMIT_AS, (4000000 * 1024, 4000000 * 1024))
    resource.setrlimit(resource.RLIMIT_NPROC, (2000, 2000))
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))

ROOT = tempfile.mkdtemp(prefix="nuconf-")
CACHE = os.path.join(ROOT, "cache")

def run1(t):
    rel, path, h = t["rel"], t["path"], t["h"]
    tmp = tempfile.mkdtemp(prefix="t-", dir=ROOT)
    cwd, home = os.path.join(tmp, "cwd"), os.path.join(tmp, "home")
    os.mkdir(cwd); os.mkdir(home)
    script = path
    fx = path[:-3] + ".files"
    if os.path.isdir(fx):
        for f in os.listdir(fx):
            s = os.path.join(fx, f)
            (shutil.copytree if os.path.isdir(s) else shutil.copy)(s, os.path.join(cwd, f))
        shutil.copy(path, cwd); script = os.path.join(cwd, os.path.basename(path))
    env = dict(os.environ, NO_COLOR="1", HOME=home, XDG_CONFIG_HOME=os.path.join(home, ".config"),
               XDG_DATA_HOME=os.path.join(home, ".local/share"), XDG_CACHE_HOME=CACHE)
    if h.get("expect") == "parses":
        argv = [BIN, "--no-config-file", "-c", "nu-check --debug " + json.dumps(script)]
    else:
        argv = [BIN, "--no-config-file", "--error-style", "plain", script]
    p = subprocess.Popen(argv, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                         preexec_fn=limits, start_new_session=True)
    try:
        so, se = p.communicate(timeout=timeout); rc = p.returncode; timed = False
    except subprocess.TimeoutExpired:
        try: os.killpg(p.pid, signal.SIGKILL)
        except OSError: pass
        so, se = p.communicate(); rc = 124; timed = True
    shutil.rmtree(tmp, ignore_errors=True)
    so, se = so.decode("utf-8", "replace"), se.decode("utf-8", "replace")
    r = dict(rel=rel, id=os.path.basename(rel)[:-3], chapter=rel.split("/")[0], expect=h.get("expect"),
             want=h.get("error", ""), rc=rc, stdout=so, stderr=se, expected=h["expected"])
    r["cls"], r["why"] = judge(h, rc, so, se, timed)
    return r

def judge(h, rc, so, se, timed):
    """run.nu's verdict, then the class. A loud refusal is never a pass."""
    out = norm(so)
    m = re.search(r"Error: (nu::[A-Za-z0-9_:]+)", se); code = m.group(1) if m else None
    refused = not realnu and re.search(r"\bunsupported: ", se) is not None
    failed = rc != 0; kind = h.get("expect"); want = h.get("error", "")
    if timed: return "harness", "timed out after %gs" % timeout
    if kind == "output":
        if failed: return ("unsupported" if refused else "other-loud"), "exited with code %d" % rc
        if out != norm(h["expected"]): return "wrong-output", "output differs"
    elif kind == "parses":
        if failed or out != "true": return ("unsupported" if refused else "other-loud"), "does not parse"
    elif kind in ("parse-error", "compile-error", "runtime-error"):
        isp = code is not None and code.startswith("nu::parser::")
        isc = code is not None and code.startswith("nu::compile::")
        if not failed: return "accepts-invalid", "expected an error, but the script succeeded"
        if refused: return "unsupported", "refused (code %s)" % code
        if code is None: return "wrong-code-or-phase", "failed without an error code"
        if kind == "parse-error" and not isp: return "wrong-code-or-phase", "expected a parse error, got " + code
        if kind == "compile-error" and not isc: return "wrong-code-or-phase", "expected a compile error, got " + code
        if kind == "runtime-error" and (isp or isc): return "wrong-code-or-phase", "expected a runtime error, got " + code
        if want and code != want: return "wrong-code-or-phase", "expected %s, got %s" % (want, code)
    else:
        return "harness", "unknown expect value %r" % kind
    if refused: return "unsupported", "passed, but refused something"
    return "pass", ""

# the tests: every .nu under tests/ outside fixture directories, active and for linux
tests = []
for d, ds, fs in os.walk(os.path.join(SUITE, "tests")):
    ds[:] = [x for x in ds if not x.endswith(".files")]
    for f in fs:
        if not f.endswith(".nu"): continue
        path = os.path.join(d, f); rel = os.path.relpath(path, os.path.join(SUITE, "tests"))
        h = header(path)
        if h.get("status", "active") == "pending" or "linux" not in platforms(h): continue
        if chapter and rel.split("/")[0] != chapter: continue
        if only and only not in f[:-3]: continue
        tests.append(dict(rel=rel, path=path, h=h))
tests.sort(key=lambda t: t["rel"])
if not tests: sys.exit("conf.py: no test matches")

try:
    with ThreadPoolExecutor(jobs) as ex: res = list(ex.map(run1, tests))
finally:
    shutil.rmtree(ROOT, ignore_errors=True)
if opt("--json"):
    with open(opt("--json"), "w") as f:
        for r in res: f.write(json.dumps(r) + "\n")

# the report: per chapter, then per class
by = {}
for r in res: by.setdefault(r["chapter"], Counter())[r["cls"]] += 1
short = ["pass", "wrongout", "accinval", "code", "unsupp", "loud", "harness"]
print("%-13s" % "chapter" + "".join("%9s" % s for s in short) + "    total")
for ch in sorted(by):
    print("%-13s" % ch + "".join("%9d" % by[ch][c] for c in CLASSES) + "    %5d" % sum(by[ch].values()))
tot = Counter(r["cls"] for r in res)
print("%-13s" % "TOTAL" + "".join("%9d" % tot[c] for c in CLASSES) + "    %5d" % len(res))
if verbose:
    for r in res:
        if r["cls"] == "pass": continue
        tail = "\n".join(norm(r["stderr"]).split("\n")[:5])
        print("---- %s  [%s] %s" % (r["rel"], r["cls"], r["why"]))
        if r["cls"] == "wrong-output": print("  expected:\n    %s\n  actual:\n    %s" % (r["expected"].replace("\n", "\n    "), norm(r["stdout"]).replace("\n", "\n    ")))
        elif tail: print("    " + tail.replace("\n", "\n    "))

if realnu:
    bad = len(res) - tot["pass"]
    print("real nu: %d of %d active tests pass" % (tot["pass"], len(res)))
    sys.exit(1 if bad else 0)

# against the expected file: only the tests that ran are compared, so a filtered run checks its part
old = {}
if os.path.exists(EXPECTED):
    for line in open(EXPECTED, encoding="utf8"):
        line = line.strip()
        if not line or line.startswith("#"): continue
        p, c = line.rsplit(" ", 1); old[p] = c
ran = {r["rel"]: r["cls"] for r in res}
whole = not chapter and not only
if update:
    new = {p: c for p, c in old.items() if p not in ran and not whole}
    new.update({p: c for p, c in ran.items() if c != "pass"})
    with open(EXPECTED, "w", encoding="utf8") as f:
        f.write("# t/nu/conf.py: the active conformance tests that do not pass, and their class. Rewritten by conf.py --update\n")
        for p in sorted(new): f.write("%s %s\n" % (p, new[p]))
    print("conf.py: wrote %s (%d entries)" % (os.path.relpath(EXPECTED), len(new)))
    sys.exit(0)
diffs = []
for p, c in sorted(ran.items()):
    was = old.get(p, "pass")
    if c == was: continue
    if c == "pass": diffs.append("%s: passes now (was %s): update the file (conf.py --update)" % (p, was))
    elif was == "pass": diffs.append("%s: FAILS now (%s), passed before" % (p, c))
    else: diffs.append("%s: %s now, was %s" % (p, c, was))
if whole:
    for p in sorted(set(old) - set(ran)): diffs.append("%s: in the expected file, but not an active test" % p)
oldwo = sum(1 for p, c in old.items() if c == "wrong-output" and p in ran)
for d in diffs: print("diff " + d)
if tot["wrong-output"] > oldwo: print("conf.py: wrong-output rose from %d to %d" % (oldwo, tot["wrong-output"]))
print("conformance: %d of %d pass, %d differ from %s" % (tot["pass"], len(res), len(diffs), os.path.relpath(EXPECTED)))
sys.exit(1 if diffs or tot["wrong-output"] > oldwo else 0)
