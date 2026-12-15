#!/usr/bin/python3 -I
# SPDX-License-Identifier: MIT
"""difftest.py REF_JUST OUR_JUST JUSTFILE... [--tsv OUT.tsv]

Differential test: for every justfile, run the same invocations through the reference just (1.59.0) and through
ours, and compare stdout, stderr and the exit code byte for byte. Nothing is executed for real: only --list,
--summary, --evaluate [VAR], --show RECIPE, and --dry-run [RECIPE ARGS] (plus error paths: unknown recipe, missing
arguments). Recipe arguments are dummies (a1, a2, ...); a variadic parameter gets two. --evaluate runs the
justfile's backticks, so every run (case discovery included) uses a fresh copy of the justfile in a throwaway
directory, recreated at the same path before each binary: neither run sees what the other's backticks did.
Prints one line per justfile (cases, passed) and every mismatch; exit 1 if any case differs."""
import os, re, shutil, subprocess, sys, tempfile

def fresh(src, work):
    """A new throwaway directory WORK holding only a copy of SRC; returns the copy's path."""
    shutil.rmtree(work, ignore_errors=True); os.makedirs(work)
    dst = os.path.join(work, os.path.basename(src)); shutil.copyfile(src, dst)
    return dst

def cases_for(path, ref):
    """Invocations for one justfile, derived from the reference's own --summary/--evaluate output plus a light
    parse of recipe signatures (from --show)."""
    def run(args):
        return subprocess.run([ref, "-f", path] + args, capture_output=True, cwd=os.path.dirname(path))
    cases = [["--list"], ["--list", "--unsorted"], ["--summary"], ["--evaluate"], ["--dry-run"], ["-n", "nope-recipe-x"]]
    summ = run(["--summary"]).stdout.decode().split()
    # private recipes too (they are runnable): names from --show of a dry list is not available, so scan the file
    names = list(summ)
    for m in re.finditer(r"^@?([A-Za-z_][A-Za-z0-9_-]*)[^\n:=]*:(?!=)", open(path).read(), re.M):
        if m.group(1) not in names and m.group(1) not in ("set", "export"):
            names.append(m.group(1))
    for name in names:
        show = run(["--show", name])
        if show.returncode != 0:
            continue
        cases.append(["--show", name])
        header = [l for l in show.stdout.decode().splitlines() if not l.startswith("#")][0]
        sig = header[: header.index(":")] if ":" in header else header
        params = sig.split()[1:]
        args, n = [], 0
        for p in params:
            n += 1
            if p.startswith("+"):
                args += ["a%d" % n, "a%db" % n]
            elif p.startswith("*"):
                args += ["a%d" % n, "a%db" % n]
            else:
                args.append("a%d" % n)
        required = [p for p in params if "=" not in p and not p.startswith("*")]
        cases.append(["--dry-run", name] + args)
        if args:
            cases.append(["-n", name])               # defaults only, or the missing-argument error
        if required:
            cases.append(["-n", name] + args[: len(required) - 1] if len(required) > 1 else ["-n", name])
    ev = run(["--evaluate"]).stdout.decode()
    for line in ev.splitlines():
        v = line.split(" ", 1)[0]
        if v:
            cases.append(["--evaluate", v])
    # dedupe, keep order
    seen, out = set(), []
    for c in cases:
        k = tuple(c)
        if k not in seen:
            seen.add(k); out.append(c)
    return out

def main():
    argv = sys.argv[1:]
    tsv = None
    if "--tsv" in argv:
        i = argv.index("--tsv"); tsv = argv[i + 1]; del argv[i:i + 2]
    ref, ours, files = argv[0], os.path.abspath(argv[1]) if "/" in argv[1] else argv[1], argv[2:]
    rows, bad = [], 0
    total_cases = total_pass = 0
    root = tempfile.mkdtemp(prefix="just-dt-")
    for src in files:
        src = os.path.abspath(src)
        work = os.path.join(root, os.path.basename(src) + ".d")
        cs = cases_for(fresh(src, work), ref)
        ok = 0
        for c in cs:
            f = fresh(src, work)
            r = subprocess.run([ref, "-f", f] + c, capture_output=True, cwd=work)
            f = fresh(src, work)
            o = subprocess.run([ours, "-f", f] + c, capture_output=True, cwd=work)
            same = (r.stdout, r.stderr, r.returncode) == (o.stdout, o.stderr, o.returncode)
            if same:
                ok += 1
            else:
                bad += 1
                print("MISMATCH %s %s" % (os.path.basename(f), " ".join(c)))
                for what, a, b in (("stdout", r.stdout, o.stdout), ("stderr", r.stderr, o.stderr)):
                    if a != b:
                        print("  %s ref: %r\n  %s our: %r" % (what, a[:400], what, b[:400]))
                if r.returncode != o.returncode:
                    print("  exit ref %d our %d" % (r.returncode, o.returncode))
        total_cases += len(cs); total_pass += ok
        rows.append((os.path.basename(f), len(cs), ok))
        print("%-60s %3d/%3d" % (os.path.basename(f), ok, len(cs)))
    print("TOTAL %d/%d cases identical, %d/%d justfiles fully identical" % (
        total_pass, total_cases, sum(1 for r in rows if r[1] == r[2]), len(rows)))
    shutil.rmtree(root, ignore_errors=True)
    if tsv:
        with open(tsv, "w") as t:
            t.write("justfile\tcases\tidentical\n")
            for r in rows:
                t.write("%s\t%d\t%d\n" % r)
    sys.exit(1 if bad else 0)

main()
