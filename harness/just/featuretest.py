#!/usr/bin/python3 -I
# SPDX-License-Identifier: MIT
"""featuretest.py REF_JUST OUR_JUST DIR... [--tsv OUT]

Differential feature/error/execution test. For every DIR/NAME.justfile, each case (one line of DIR/NAME.cases,
shell-split; default cases if there is no .cases file) runs in a throwaway copy: the justfile is copied to
WORK/NAME/justfile, the reference runs there, the directory is recreated from scratch at the same path, and ours
runs there (same path, so justfile_directory() and pwd agree). Recipes really execute (they only echo/print/exit).
stdout, stderr and the exit code must be byte-identical."""
import os, re, shlex, shutil, subprocess, sys, tempfile

DEFAULT = ["--list", "--summary", "--evaluate", "-n", "", "r", "a", "-n r " + " ".join("x%d" % i for i in range(40))]

def run(binary, args, work, src, setup=None, cwd=None):
    if os.path.exists(work):
        shutil.rmtree(work)
    os.makedirs(work)
    with open(os.path.join(work, "justfile"), "wb") as f:
        f.write(src)
    if setup:
        subprocess.run(["sh", "-c", setup], cwd=work, check=True)
    env = dict(os.environ)
    env.pop("JUST_TEST_UNSET_VAR", None)
    env["JUST_TEST_SET_VAR"] = "setval"
    env.pop("JUST_TEST_DEFINITELY_UNSET", None)
    try:
        p = subprocess.run([binary] + args, capture_output=True, stdin=subprocess.DEVNULL, cwd=os.path.join(work, cwd or ""), env=env, timeout=60)
        return p.stdout, p.stderr, p.returncode
    except subprocess.TimeoutExpired:
        return None   # a timeout is never parity, even when both sides hang

def main():
    argv = sys.argv[1:]
    tsv = None
    if "--tsv" in argv:
        i = argv.index("--tsv"); tsv = argv[i + 1]; del argv[i:i + 2]
    ref, ours = argv[0], os.path.abspath(argv[1]) if "/" in argv[1] else argv[1]
    root = tempfile.mkdtemp(prefix="just-ft-")
    rows, bad, total, passed = [], 0, 0, 0
    for d in argv[2:]:
        for name in sorted(os.listdir(d)):
            if not name.endswith(".justfile"):
                continue
            stem = name[: -len(".justfile")]
            src = open(os.path.join(d, name), "rb").read()
            cf = os.path.join(d, stem + ".cases")
            cases = [l.rstrip("\n") for l in open(cf)] if os.path.exists(cf) else DEFAULT
            sf = os.path.join(d, stem + ".setup")
            setup = open(sf).read() if os.path.exists(sf) else None
            work = os.path.join(root, stem)
            ok = 0
            for c in cases:
                args = shlex.split(c)
                cwd = None
                if args and args[0].startswith("@cwd="):     # "@cwd=sub/dir just-args...": run from a subdirectory
                    cwd = args.pop(0)[5:]
                r = run(ref, args, work, src, setup, cwd)
                o = run(ours, args, work, src, setup, cwd)
                if o is not None:   # --version names dialectsh first (spec/00-naming.md): "dialectsh V (just X compatible subset)" is "just X"
                    o = (re.sub(rb"^dialectsh \S+ \(just (\S+) compatible subset\)$", rb"just \1", o[0], flags=re.M),) + o[1:]
                if r is None or o is None:
                    bad += 1
                    print("TIMEOUT %s/%s: just %s (%s)" % (os.path.basename(d), stem, c,
                          " and ".join(w for w, x in (("reference", r), ("ours", o)) if x is None)))
                elif r == o:
                    ok += 1
                else:
                    bad += 1
                    print("MISMATCH %s/%s: just %s" % (os.path.basename(d), stem, c))
                    for what, a, b in (("stdout", r[0], o[0]), ("stderr", r[1], o[1])):
                        if a != b:
                            print("  %s ref: %r\n  %s our: %r" % (what, a[:600], what, b[:600]))
                    if r[2] != o[2]:
                        print("  exit ref %d our %d" % (r[2], o[2]))
            total += len(cases); passed += ok
            rows.append(("%s/%s" % (os.path.basename(d), stem), len(cases), ok))
            print("%-40s %3d/%3d" % (rows[-1][0], ok, len(cases)))
    shutil.rmtree(root, ignore_errors=True)
    print("TOTAL %d/%d cases identical, %d/%d justfiles fully identical" % (
        passed, total, sum(1 for r in rows if r[1] == r[2]), len(rows)))
    if tsv:
        with open(tsv, "w") as t:
            t.write("justfile\tcases\tidentical\n")
            for r in rows:
                t.write("%s\t%d\t%d\n" % r)
    sys.exit(1 if bad else 0)

main()
