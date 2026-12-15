#!/bin/sh
# SPDX-License-Identifier: MIT
# differential make tests: t/make/diff.sh [build dir] [case ...]. Each case t/make/cases/NAME.mk is the Makefile of a
# fresh directory; its comment lines `#> args` run make with args, `#! command` runs sh in that directory (setup, touch,
# sleep). Every step runs in two copies, under GNU make (/usr/bin/make) and under dsh-make (called `make` through a
# link, so the messages and $(MAKE) read the same); stdout, stderr and the status must match, the directory as @DIR@.
# Prints ok/BAD per case and a total. GNU make is a reference only (black box).
H=$(realpath "$(dirname "$0")/../.."); B=$(realpath "${1:-$H/.tmp/frontends}"); [ $# -gt 0 ] && shift
GNU=${GNU_MAKE:-/usr/bin/make}; C="$H/harness/make/cases"; T=$(mktemp -d); mkdir "$T/bin" "$T/gbin"; ln -s "$B/dsh" "$T/bin/make"; ln -s "$GNU" "$T/gbin/make"
pass=0; fail=0; list="$*"; [ -n "$list" ] || list=$(cd "$C" && ls *.mk | sed 's/\.mk$//')
run() { # run WHICH DIR ARGS...: one make step, its output in DIR.out (the directory replaced)
  w=$1 d=$2; shift 2
  if [ "$w" = gnu ]; then (cd "$d" && PATH="$T/gbin:$PATH" timeout 60 make "$@" </dev/null >"$d.o1" 2>"$d.o2"; echo "status $?" >"$d.o3")
  else (cd "$d" && PATH="$T/bin:$PATH" timeout 60 make "$@" </dev/null >"$d.o1" 2>"$d.o2"; echo "status $?" >"$d.o3"); fi
  for f in o1 o2 o3; do sed "s|$d|@DIR@|g; s|/tmp/GMfifo[0-9]*|@FIFO@|g; s|fifo:[^ ]*dsh-make-[^ ]*|fifo:@FIFO@|g" "$d.$f"; done > "$d.out"; }
for c in $list; do
  [ -f "$C/$c.mk" ] || { echo "missing case $c" >&2; exit 2; }
  rm -rf "$T/g" "$T/d"; mkdir "$T/g" "$T/d"; cp "$C/$c.mk" "$T/g/Makefile"; cp "$C/$c.mk" "$T/d/Makefile"
  bad=""; n=0
  while IFS= read -r line; do
    case $line in
      '#! '*) cmd=${line#\#! }; (cd "$T/g" && timeout 60 sh -c "$cmd" </dev/null >/dev/null 2>&1); (cd "$T/d" && timeout 60 sh -c "$cmd" </dev/null >/dev/null 2>&1) ;;
      '#>'*) n=$((n + 1)); args=${line#\#>}
        eval "set -- $args"; run gnu "$T/g" "$@"; run dsh "$T/d" "$@"
        if ! cmp -s "$T/g.out" "$T/d.out"; then bad="$bad
--- step $n: make$args
$(diff "$T/g.out" "$T/d.out" | head -${DIFFLINES:-12})"; fi ;;
    esac
  done < "$C/$c.mk"
  if [ -z "$bad" ]; then pass=$((pass + 1)); echo "ok $c"; else fail=$((fail + 1)); echo "BAD $c$bad"; fi
done
rm -rf "$T"
echo "diff: $pass ok, $fail bad"
[ $fail = 0 ]
