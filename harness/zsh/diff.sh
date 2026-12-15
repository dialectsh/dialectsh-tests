#!/bin/sh
# SPDX-License-Identifier: MIT
# t/zsh/diff.sh [-v] [case ...]: dialectsh-zsh against zsh 5.9 (black box). Each t/zsh/cases/NAME.zsh is copied to a fresh
# temp dir as t.zsh, with a few files to glob (a/, b/, c.txt, d.txt, .hid, l -> c.txt), and run there as `zsh -f t.zsh`
# and as `dialectsh-zsh t.zsh`. Compared: stdout and the exit status (they must be identical); stderr is compared too
# and counted apart (messages may be worded differently). -v shows the differences.
# ZSH_REF (default /usr/bin/zsh, zsh 5.9 built from source) and ZSH_DSH pick the two.
cd "$(dirname "$0")/../.." || exit 2
V=0; [ "${1:-}" = -v ] && { V=1; shift; }
REF=${ZSH_REF:-/usr/bin/zsh}; DSH=${ZSH_DSH:-$PWD/.tmp/frontends/dialectsh-zsh}
[ -x "$REF" ] || { echo "diff.sh: no reference zsh (ZSH_REF)" >&2; exit 2; }
CASES=$PWD/harness/zsh/cases
TMP=$(mktemp -d "${TMPDIR:-/tmp}/zsh-diff.XXXXXX") || exit 2
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$TMP/cache}
trap 'rm -rf "$TMP"' EXIT
run() { # case tool dir
  mkdir -p "$3/w/a/x" "$3/w/b" && cp "$1" "$3/w/t.zsh"
  ( cd "$3/w" && printf 'c\n' > c.txt && printf 'dd\n' > d.txt && : > .hid && : > a/x/deep.txt && : > a/e.txt && ln -s c.txt l && chmod +x d.txt
    if [ "$2" = "$REF" ]; then timeout 60 "$2" -f t.zsh; else timeout 60 "$2" t.zsh; fi > ../out 2> ../err < /dev/null; echo "status=$?" >> ../out )
  sed -e "s|$3/w|DIR|g" -e 's|^zsh:|t.zsh:|' "$3/err" > "$3/err.n"
}
pass=0; fail=0; failed=; epass=0; tmo=0
# the watchdog (timeout 20) fired on one side: 124, or 137 after a KILL. Two timeouts compare equal, so this is checked
# first and is a failure of its own, never a pass
timedout() { case $(tail -n 1 "$1") in status=124|status=137) return 0;; esac; return 1; }
if [ $# -gt 0 ]; then list=; for c in "$@"; do list="$list $CASES/$c.zsh"; done; else list=$(ls "$CASES"/*.zsh); fi
for c in $list; do
  name=$(basename "$c" .zsh)
  ( ulimit -u 2000; run "$c" "$REF" "$TMP/r-$name" )
  ( ulimit -v 4000000; ulimit -u 2000; run "$c" "$DSH" "$TMP/d-$name" )
  sed -i -e "s|$TMP/[rd]-$name/w|DIR|g" "$TMP/r-$name/out" "$TMP/d-$name/out"
  if timedout "$TMP/r-$name/out" || timedout "$TMP/d-$name/out"; then fail=$((fail + 1)); tmo=$((tmo + 1)); failed="$failed $name(timeout)"
  elif cmp -s "$TMP/r-$name/out" "$TMP/d-$name/out"; then pass=$((pass + 1))
  else fail=$((fail + 1)); failed="$failed $name"; [ $V = 1 ] && { echo "--- $name: stdout"; diff "$TMP/r-$name/out" "$TMP/d-$name/out" | head -40; }; fi
  if cmp -s "$TMP/r-$name/err.n" "$TMP/d-$name/err.n"; then epass=$((epass + 1)); elif [ $V = 1 ]; then echo "--- $name: stderr"; diff "$TMP/r-$name/err.n" "$TMP/d-$name/err.n" | head -10; fi
done
echo "zsh diff: $pass/$((pass + fail)) identical (stdout and status), stderr identical in $epass, timeouts $tmo${failed:+; differ:$failed}"
[ $fail = 0 ] && [ $((pass + fail)) -gt 0 ]
