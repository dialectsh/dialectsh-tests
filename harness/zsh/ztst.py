#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# t/zsh/ztst.py: run zsh's own Test/*.ztst files against dialectsh-zsh (and the reference zsh), one test per process.
# Each test runs as: its file's %prep code, then the test's code, in a fresh directory. A test passes when its status
# and stdout are what the file expects (stderr is not compared). Tests that lean on the state earlier tests left behind
# fail here under both shells, so the reference's count under the same runner is the ceiling.
# The .ztst files are zsh's, read from ZTST_DIR (an unpacked zsh source tree); they are never copied into this repo.
# usage: ztst.py [-v] [file.ztst ...]     env: ZTST_DIR, ZSH_REF, ZSH_DSH
import os, sys, re, subprocess, tempfile, fnmatch, concurrent.futures as cf

HERE = os.path.dirname(os.path.abspath(__file__))
PROTO = os.path.dirname(os.path.dirname(HERE))
TDIR = os.environ.get("ZTST_DIR", os.path.join(HERE, "../../zsh/Test"))
REF = os.environ.get("ZSH_REF", "/usr/bin/zsh")
DSH = os.environ.get("ZSH_DSH", os.path.join(PROTO, "build", "dialectsh-zsh"))
# (the stubs ztst.zsh gives every test)
STUB = """ZTST_testdir=$PWD
ZTST_srcdir=%s
ZTST_skip=
ZTST_fd=2
ZTST_verbose=0
ZTST_hashmark() { : }
ZTST_test() { : }
""" % TDIR

def parse(path):
    sec, prep, tests, cur = None, [], [], None
    lines = open(path, encoding="utf-8", errors="replace").read().split("\n")
    i = 0
    while i < len(lines):
        l = lines[i]
        if l.startswith("%"):
            sec = l[1:].strip()
            i += 1
            continue
        if l.startswith("#") and not (cur and cur.get("st") is not None):
            i += 1
            continue
        if sec == "prep":
            if l.strip():
                prep.append(l)
        elif sec == "test":
            if cur is None:
                if l[:1] in (" ", "\t") and l.strip():
                    cur = {"code": [l], "st": None, "out": [], "pat": [], "flags": "", "name": ""}
            elif cur["st"] is None:
                if l[:1] in (" ", "\t") or not l.strip():
                    cur["code"].append(l)
                else:
                    m = re.match(r"^(-|\d+)([a-zA-Z]*):(.*)$", l)
                    if not m:
                        cur = None
                    else:
                        cur["st"], cur["flags"], cur["name"] = m.group(1), m.group(2), m.group(3)
            else:
                if l.startswith(">"):
                    cur["out"].append(l[1:])
                elif l.startswith("*>"):
                    cur["out"].append(l[2:])
                    cur["pat"].append(len(cur["out"]) - 1)
                elif l.startswith(("?", "*?", "F:")):
                    pass
                else:
                    tests.append(cur)
                    cur = None
                    continue
        i += 1
    if cur and cur["st"] is not None:
        tests.append(cur)
    return prep, tests

def run(shell, prep, t):
    d = tempfile.mkdtemp(prefix="ztst.", dir=os.environ.get("TMPDIR", "/tmp"))
    src = STUB + "\n".join(prep) + "\n" + "\n".join(t["code"]) + "\n"
    with open(os.path.join(d, "t.zsh"), "w") as f:
        f.write(src)
    env = dict(os.environ, HOME=d, XDG_CACHE_HOME=os.environ.get("XDG_CACHE_HOME", os.path.join(d, ".cache")), TERM="dumb", LANG="C.UTF-8", LC_ALL="C.UTF-8")
    args = [shell, "-f", "t.zsh"] if shell == REF else [shell, "t.zsh"]
    try:
        p = subprocess.run(["sh", "-c", 'ulimit -v 4000000; ulimit -u 2000; exec timeout 60 "$@"', "sh"] + args, cwd=d, env=env,
                           stdin=subprocess.DEVNULL, capture_output=True, timeout=30)
        out, st = p.stdout.decode("utf-8", "replace"), p.returncode
    except subprocess.TimeoutExpired:
        out, st = "", 124
    subprocess.run(["rm", "-rf", d])
    got = out.split("\n")
    if got and got[-1] == "":
        got.pop()
    ok = t["st"] == "-" or int(t["st"]) == st
    if ok and "d" not in t["flags"]:
        if len(got) != len(t["out"]):
            ok = False
        else:
            for k, (g, e) in enumerate(zip(got, t["out"])):
                if (fnmatch.fnmatchcase(g, e) if k in t["pat"] else g == e) is False:
                    ok = False
                    break
    return ok, st, got

def main():
    av = sys.argv[1:]
    verbose = "-v" in av
    av = [a for a in av if a != "-v"]
    files = av or sorted(f for f in os.listdir(TDIR) if f.endswith(".ztst"))
    tot = {"n": 0, "ref": 0, "ours": 0, "both": 0}
    with cf.ThreadPoolExecutor(8) as ex:
        for f in files:
            prep, tests = parse(os.path.join(TDIR, os.path.basename(f)))
            refs = list(ex.map(lambda t: run(REF, prep, t), tests))
            ours = list(ex.map(lambda t: run(DSH, prep, t), tests))
            nr = sum(1 for r in refs if r[0])
            no = sum(1 for o in ours if o[0])
            nb = sum(1 for r, o in zip(refs, ours) if r[0] and o[0])
            print("%-24s tests %3d  zsh %3d  ours %3d  (of zsh's passes %3d)" % (f, len(tests), nr, no, nb))
            if verbose:
                for t, r, o in zip(tests, refs, ours):
                    if r[0] and not o[0]:
                        print("  FAIL %s: status %s, got %r" % (t["name"], o[1], o[2][:6]))
            for k, v in (("n", len(tests)), ("ref", nr), ("ours", no), ("both", nb)):
                tot[k] += v
    print("ztst TOTAL: tests %d, zsh passes %d, ours %d (%d of zsh's passes)" % (tot["n"], tot["ref"], tot["ours"], tot["both"]))

main()
