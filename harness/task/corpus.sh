#!/bin/sh
# SPDX-License-Identifier: MIT
# Taskfiles of real projects: dialectsh-task against go-task on --list, --list-all, and --dry and --summary of every
# task (spec/15-task.md). The Taskfiles are not in the repository: fetch them (raw files of a dozen projects) into a
# directory, one subdirectory per project with its Taskfile and the files it includes.
# usage: t/task/corpus.sh [-v] DIR      (from proto/; TASK_REF: the go-task binary)
# Each check runs in a fresh copy of the project's directory; stdout, stderr (the temporary path as $DIR) and the
# exit status must be equal. Dynamic (sh:) variables run in both, so commands such as git fail alike there.
# go-task runs deps at once and dialectsh-task one after another: a --dry whose lines differ only in order counts
# apart.
here=$(cd "$(dirname "$0")" && pwd)
DT="$(cd "$here/../../.tmp/frontends" && pwd)/dialectsh-task"
REF=${TASK_REF:-$(command -v task)}
verbose=; [ "$1" = -v ] && { verbose=1; shift; }
src=${1:?usage: corpus.sh [-v] DIR}
[ -x "$REF" ] || { echo "corpus.sh: no go-task (set TASK_REF)"; exit 2; }
tmp=$(mktemp -d "${TMPDIR:-/tmp}/taskcorpus.XXXXXX")
export NO_COLOR=1 XDG_CACHE_HOME="$tmp/cache"
pass=0 fail=0 order=0
run() { # project dir, taskfile, args... -> compare
  d=$1 tf=$2; shift 2
  w="$tmp/w"
  for side in a b; do
    if [ $side = a ]; then prog="$REF --color=false"; else prog=$DT; fi
    rm -rf "$w"; mkdir "$w"; cp -R "$d"/. "$w"/
    sub=$(dirname "$tf")
    (cd "$w/$sub" && ulimit -u 2000 && timeout 60 $prog -t "$(basename "$tf")" "$@" >"$tmp/o" 2>"$tmp/e" </dev/null; echo $? >"$tmp/r")
    { cat "$tmp/r"; echo "--- out"; sed "s|$w|\$DIR|g" "$tmp/o"; echo "--- err"; sed "s|$w|\$DIR|g" "$tmp/e"; } >"$tmp/$side"
  done
  if cmp -s "$tmp/a" "$tmp/b"; then pass=$((pass + 1))
  elif [ "$1" = --dry ] && [ "$(sort "$tmp/a")" = "$(sort "$tmp/b")" ]; then order=$((order + 1))
  else fail=$((fail + 1)); echo "FAIL $(basename "$d")/$tf $*"
    [ -n "$verbose" ] && diff "$tmp/a" "$tmp/b" | head -${DIFFLINES:-12}
  fi
}
for d in "$src"/*/; do
  d=${d%/}
  for tf in $(cd "$d" && find . -maxdepth 2 -name 'Taskfile.y*ml' | sed 's|^\./||' | sort); do
    run "$d" "$tf" --list
    run "$d" "$tf" --list-all
    # the task names, from go-task's own listing
    names=$(cd "$d/$(dirname "$tf")" && ulimit -u 2000 && timeout 60 $REF --color=false -t "$(basename "$tf")" --list-all 2>/dev/null | sed -n 's/^\* \([^ ]*\):  .*/\1/p; s/^\* \([^ ]*\):$/\1/p')
    for n in $names; do
      run "$d" "$tf" --dry "$n"
      run "$d" "$tf" --summary "$n"
    done
  done
done
rm -rf "$tmp"
echo "task corpus: $pass passed, $order equal but for the order of parallel deps (--dry), $fail failed"
[ "$fail" = 0 ]
