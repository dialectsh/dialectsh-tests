#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# t/zsh/corpus.py: real zsh scripts (oh-my-zsh lib and plugins, zsh-users plugins, pure, zsh-defer) under dialectsh-zsh.
# The corpus is cached untracked in ../src-cache/zsh/ (ZSH_CORPUS). For each *.zsh file:
#   parse   - dialectsh-zsh -n accepts it (zsh -n is the reference: files zsh itself rejects are left out)
#   source  - sourcing it non-interactively, then listing the functions it defined, gives what zsh gives;
#             or dialectsh-zsh refuses loudly (a zle/compdef/bindkey line: counted as refused, never as a pass)
# usage: corpus.py [-v]
import os, sys, subprocess, tempfile, concurrent.futures as cf

HERE = os.path.dirname(os.path.abspath(__file__))
PROTO = os.path.dirname(os.path.dirname(HERE))
CORPUS = os.environ.get("ZSH_CORPUS", os.path.join(os.path.dirname(PROTO), "..", "..", "..", "src-cache", "zsh"))
if not os.path.isdir(CORPUS):
    CORPUS = os.path.join(os.path.dirname(PROTO), "src-cache", "zsh")
REF = os.environ.get("ZSH_REF", "/usr/bin/zsh")
DSH = os.environ.get("ZSH_DSH", os.path.join(PROTO, "build", "dialectsh-zsh"))
# (what is printed after sourcing: the functions, and the aliases' names)
PROBE = '''b=" ${(ok)functions} ${(ok)aliases} "
source "$1" >/dev/null </dev/null; st=$?
print -r -- "st=$st"
for x in ${(ok)functions} ${(ok)aliases}; do [[ $b == *" $x "* ]] || print -r -- $x; done
'''

def sh(args, cwd, src=None):
    try:
        p = subprocess.run(["sh", "-c", 'ulimit -v 4000000; ulimit -u 2000; exec timeout 60 "$@"', "sh"] + args, cwd=cwd,
                           stdin=subprocess.DEVNULL, capture_output=True, timeout=30,
                           env=dict(os.environ, HOME=cwd, TERM="dumb", LC_ALL="C.UTF-8", XDG_CACHE_HOME=os.environ.get("XDG_CACHE_HOME", os.path.join(cwd, ".cache"))))
        return p.returncode, p.stdout.decode("utf-8", "replace"), p.stderr.decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        return 124, "", ""

def one(path):
    d = tempfile.mkdtemp(prefix="zcorp.", dir=os.environ.get("TMPDIR", "/tmp"))
    with open(os.path.join(d, "probe.zsh"), "w") as f:
        f.write(PROBE)
    r = {"path": os.path.relpath(path, CORPUS)}
    st, _, _ = sh([REF, "-f", "-n", path], d)
    r["refparse"] = st == 0
    st, _, err = sh([DSH, "-n", path], d)
    r["parse"] = st == 0
    r["perr"] = err.strip().split("\n")[0] if st else ""
    st1, out1, _ = sh([REF, "-f", "probe.zsh", path], d)
    st2, out2, err2 = sh([DSH, "probe.zsh", path], d)
    r["same"] = st1 == st2 and out1 == out2
    r["refused"] = "not supported in zsh script mode" in err2
    r["serr"] = err2.strip().split("\n")[0] if not r["same"] else ""
    subprocess.run(["rm", "-rf", d])
    return r

def main():
    verbose = "-v" in sys.argv
    files = []
    for root, dirs, fs in os.walk(CORPUS):
        dirs[:] = sorted(x for x in dirs if x not in ("dl", "tests", "test", "spec"))
        files += [os.path.join(root, f) for f in sorted(fs) if f.endswith(".zsh")]
    with cf.ThreadPoolExecutor(8) as ex:
        res = list(ex.map(one, files))
    res = [r for r in res if r["refparse"]]
    n = len(res)
    parse = sum(r["parse"] for r in res)
    same = sum(r["same"] for r in res)
    refused = sum(1 for r in res if not r["same"] and r["refused"])
    silent = [r for r in res if not r["same"] and not r["refused"]]
    if verbose:
        for r in res:
            if not r["parse"]:
                print("PARSE %s: %s" % (r["path"], r["perr"]))
        for r in silent:
            print("DIFF  %s: %s" % (r["path"], r["serr"]))
    print("zsh corpus: %d files zsh -n accepts; parse %d/%d; source identical %d, refused loudly %d, differ %d" % (n, parse, n, same, refused, len(silent)))

main()
