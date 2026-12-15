#!/usr/bin/python3 -I
# SPDX-License-Identifier: MIT
"""unsupported.py OUR_JUST REF_JUST DIR: every DIR/NAME.justfile uses something outside the subset. For each case
(NAME.cases lines, else `` (default recipe) and `--list`), ours must exit non-zero, print nothing on stdout and say
"unsupported:" on stderr, and have done nothing: no file appears in its directory and no shell or interpreter starts
(sh, bash, env, python3, perl, lua on PATH are shims that leave a marker). The reference's exit code is
recorded too, to show it is a real just feature."""
import os, shlex, shutil, subprocess, sys, tempfile

ours, ref, d = os.path.abspath(sys.argv[1]), sys.argv[2], sys.argv[3]
root = tempfile.mkdtemp(prefix="just-us-")
shim = os.path.join(root, ".shim"); marker = os.path.join(root, ".ran")
os.makedirs(shim)
for prog in ("sh", "bash", "env", "python3", "perl", "lua"):
    real = shutil.which(prog)
    with open(os.path.join(shim, prog), "w") as f:
        f.write("#!/bin/sh\necho %s >> '%s'\nexec %s \"$@\"\n" % (prog, marker, real or "false"))
    os.chmod(os.path.join(shim, prog), 0o755)
bad = total = 0
for name in sorted(os.listdir(d)):
    if not name.endswith(".justfile"):
        continue
    stem = name[:-9]
    cf = os.path.join(d, stem + ".cases")
    cases = [l.rstrip("\n") for l in open(cf)] if os.path.exists(cf) else ["", "--list"]
    for c in cases:
        work = os.path.join(root, stem)
        shutil.rmtree(work, ignore_errors=True); os.makedirs(work)
        shutil.copy(os.path.join(d, name), os.path.join(work, "justfile"))
        if os.path.exists(marker): os.remove(marker)
        oenv = dict(os.environ, PATH=shim + os.pathsep + os.environ.get("PATH", ""))
        o = subprocess.run([ours] + shlex.split(c), capture_output=True, cwd=work, stdin=subprocess.DEVNULL, timeout=30, env=oenv)
        side = sorted(os.listdir(work)) != ["justfile"] or os.path.exists(marker)
        env = dict(os.environ, EDITOR="true", VISUAL="true")   # the reference's --edit must not open an editor
        try:
            r = subprocess.run([ref] + shlex.split(c), capture_output=True, cwd=work, stdin=subprocess.DEVNULL, timeout=30, env=env)
        except subprocess.TimeoutExpired:
            r = subprocess.CompletedProcess([], -1, b"", b"")
        ok = o.returncode != 0 and o.stdout == b"" and b"unsupported:" in o.stderr and b"internal error" not in o.stderr and not side
        total += 1
        if not ok:
            bad += 1
        first = o.stderr.decode(errors="replace").splitlines()[0] if o.stderr else ""
        if side: first = "SIDE EFFECT (%s) " % (open(marker).read().split() if os.path.exists(marker) else sorted(os.listdir(work))) + first
        print("%-4s %-28s %-28s ours=%d ref=%d  %s" % ("ok" if ok else "FAIL", stem, c or "(default)", o.returncode, r.returncode, first))
shutil.rmtree(root, ignore_errors=True)
print("TOTAL %d/%d unsupported cases fail loudly" % (total - bad, total))
sys.exit(1 if bad else 0)
