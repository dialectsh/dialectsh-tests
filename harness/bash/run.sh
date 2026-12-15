#!/bin/sh
# SPDX-License-Identifier: MIT
# differential tests: each cases/*.sh runs under /usr/bin/bash (the oracle) and under our bash; stdout, stderr,
# status and the files the case leaves behind must agree.
# Each engine starts in a fresh, empty directory at the same path; captures are kept outside it.
# A case that hits the watchdog fails, even when both engines time out.
# usage: t/bash/run.sh [-v] [case...]; V=-asan tests build-asan (as build.sh names it), VLIMIT=unlimited for a sanitizer build,
# WATCHDOG=seconds (10) for a slow one
# cases given are taken from where we were started; a case that is not there fails the run
here=$PWD
cd "$(dirname "$0")" || exit 2
ours=$(cd ../../.tmp/frontends && pwd)/bash
[ -x "$ours" ] || { echo "bash diff: $ours missing" >&2; exit 2; }
v=0; [ "$1" = -v ] && { v=1; shift; }
ulimit -v ${VLIMIT:-4000000}; ulimit -u 2000
pass=0 fail=0 failed=
tmp=${TMPDIR:-/tmp}/dshbash.$$; mkdir -p "$tmp/res"; trap 'chmod -R u+rwx "$tmp" 2>/dev/null; rm -rf "$tmp"' EXIT
w=$tmp/w
if [ $# -gt 0 ]; then
  for f; do case $f in /*) a=$f;; *) a=$here/$f;; esac
    [ -f "$a" ] || { echo "bash diff: no case $f" >&2; exit 2; }
    set -- "$@" "$a"; shift; done
else set -- "$PWD"/cases/*.sh; fi
# run ENGINE KEY CASE: run it in a fresh $w; KEY.out/.err/.st/.files land in $tmp/res
run() {
  chmod -R u+rwx "$w" 2>/dev/null; rm -rf "$w"; mkdir "$w"
  s=$(date +%s)
  ( cd "$w" && exec timeout -k 3 ${WATCHDOG:-10} "$1" "$3" ) >"$tmp/res/$2.out" 2>"$tmp/res/$2.err" </dev/null
  st=$?
  # the watchdog fired: 124 (TERM) or 137 (KILL after -k) at the deadline; a quick `exit 124` is the script's own
  if { [ $st = 124 ] || [ $st = 137 ]; } && [ $(( $(date +%s) - s )) -ge ${WATCHDOG:-10} ]; then st="watchdog expired"; fi
  echo "$st" >"$tmp/res/$2.st"
  ( cd "$w" && find . -mindepth 1 \( -type f -exec sh -c 'printf "%s %s\n" "$1" "$(cksum <"$1")"' _ {} \; -o -printf '%p %y\n' \) | LC_ALL=C sort ) >"$tmp/res/$2.files" 2>/dev/null
}
for f; do
  n=$(basename "$f" .sh)
  run "${BASH_REF:-/usr/bin/bash}" e "$f"
  run "$ours" o "$f"
  sed -i "s|/usr/bin/bash|bash|g; s|$PWD/||g" "$tmp"/res/e.err "$tmp"/res/o.err
  ok=1
  for k in out err st files; do cmp -s "$tmp/res/e.$k" "$tmp/res/o.$k" || ok=0; done
  grep -q watchdog "$tmp/res/e.st" "$tmp/res/o.st" && ok=0
  if [ $ok = 1 ]; then pass=$((pass+1))
  else fail=$((fail+1)); failed="$failed $n"
    if [ $v = 1 ]; then echo "=== $n"; for k in out err st files; do
      if ! cmp -s "$tmp/res/e.$k" "$tmp/res/o.$k" || { [ $k = st ] && grep -q watchdog "$tmp/res/e.st"; }; then
        echo "--- $k (bash vs ours)"; diff "$tmp/res/e.$k" "$tmp/res/o.$k" | head -20; fi; done; fi
  fi
done
echo "bash diff: $pass passed, $fail failed${failed:+:$failed}"
[ $fail = 0 ]
