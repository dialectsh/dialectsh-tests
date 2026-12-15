#!/bin/sh
# SPDX-License-Identifier: MIT
# Differential test of dialectsh-task against go-task (spec/15-task.md).
# usage: t/task/diff.sh [-v] [case...]      (from proto/; TASK_REF: the go-task binary, default `task` on PATH)
# A case is a directory t/task/cases/NAME/: its files (a Taskfile and what it needs) and NAME/.cases, one shell
# line per check, run in a fresh copy of the directory with $T the task program. Both programs' stdout, stderr,
# exit status and the files left behind are compared (files under .task/ by name only: the checksums are each
# program's own). The temporary directory's name reads as $DIR. Line prefixes:
#   @nostderr  stderr is not compared (go-task's decorated YAML error excerpts)
#   @sorted    stdout and stderr compared as sorted lines (go-task runs deps at once; dialectsh in order)
#   @rc        only the exit status and stdout are compared
here=$(cd "$(dirname "$0")" && pwd)
build=$(cd "$here/../../.tmp/frontends" && pwd)
DT="$build/dialectsh-task"
REF=${TASK_REF:-$(command -v task)}
[ -x "$REF" ] || { echo "diff.sh: no go-task (set TASK_REF)"; exit 2; }
verbose=; [ "$1" = -v ] && { verbose=1; shift; }
tmp=$(mktemp -d "${TMPDIR:-/tmp}/taskdiff.XXXXXX")
export NO_COLOR=1 XDG_CACHE_HOME="$tmp/cache"
pass=0 fail=0 failed=
cases=$*; [ -n "$cases" ] || cases=$(cd "$here/cases" && ls)
# one run: $1 = program, $2 = case dir, $3 = line, $4 = out prefix
one() {
  w="$tmp/w"; rm -rf "$w"; mkdir "$w"; cp -R "$2"/. "$w"/; rm -f "$w/.cases"
  (cd "$w" && T="$1" && export T && ulimit -u 2000 && timeout 60 sh -c "$3" >"$4.out" 2>"$4.err"; echo $? >"$4.rc")
  (cd "$w" && find . -path ./.task -prune -o -type f -print | sort | while read -r f; do echo "== $f"; cat "$f"; done
   [ -d .task ] && find .task -type f | sort) >"$4.files" 2>&1
  for f in out err; do sed "s|$w|\$DIR|g" "$4.$f" >"$4.$f.n"; done
}
for c in $cases; do
  d="$here/cases/$c"
  n=0
  while IFS= read -r line || [ -n "$line" ]; do
    case $line in ''|'#'*) continue;; esac
    n=$((n + 1)); mode=
    case $line in @nostderr\ *) mode=nostderr; line=${line#@nostderr };; @sorted\ *) mode=sorted; line=${line#@sorted };; @rc\ *) mode=rc; line=${line#@rc };; esac
    one "$REF --color=false" "$d" "$line" "$tmp/a"
    one "$DT" "$d" "$line" "$tmp/b"
    if [ "$mode" = sorted ]; then for x in a b; do for f in out err; do sort "$tmp/$x.$f.n" >"$tmp/$x.$f.s"; mv "$tmp/$x.$f.s" "$tmp/$x.$f.n"; done; done; fi
    bad=
    cmp -s "$tmp/a.rc" "$tmp/b.rc" || bad="$bad rc"
    cmp -s "$tmp/a.out.n" "$tmp/b.out.n" || bad="$bad stdout"
    [ "$mode" = nostderr ] || [ "$mode" = rc ] || cmp -s "$tmp/a.err.n" "$tmp/b.err.n" || bad="$bad stderr"
    [ "$mode" = rc ] || cmp -s "$tmp/a.files" "$tmp/b.files" || bad="$bad files"
    if [ -z "$bad" ]; then pass=$((pass + 1))
    else fail=$((fail + 1)); failed="$failed $c:$n"
      echo "FAIL $c:$n [$line]:$bad"
      if [ -n "$verbose" ]; then
        for f in rc out.n err.n files; do cmp -s "$tmp/a.$f" "$tmp/b.$f" || { echo "--- $f (go-task / dialectsh-task)"; diff "$tmp/a.$f" "$tmp/b.$f" | head -20; }; done
      fi
    fi
  done <"$d/.cases"
done
rm -rf "$tmp"
echo "task diff: $pass passed, $fail failed"
[ "$fail" = 0 ]
