#!/bin/sh
# SPDX-License-Identifier: MIT
# t/ninja/diff.sh [-v] [case ...]: dialectsh-ninja against ninja 1.13 (black box). Each t/ninja/cases/NAME.sh runs in a fresh
# temp dir, once with N=ninja and once with N=build/dialectsh-ninja; it writes a build.ninja, runs `n ARGS` (prints the
# status after each run) and `tick` (waits for the next file time) as it likes. Compared: stdout, stderr, the files left
# (names and contents, .ninja_deps by its presence) and the .ninja_log entries (output and command hash). -v shows diffs.
# NINJA_REF (default ninja) and NINJA_DSH (default build/dialectsh-ninja) pick the two.
cd "$(dirname "$0")/../.." || exit 2
V=0; [ "${1:-}" = -v ] && { V=1; shift; }
REF=${NINJA_REF:-$(command -v ninja)}; DSH=${NINJA_DSH:-$PWD/.tmp/frontends/dialectsh-ninja}
[ -x "$REF" ] || { echo "diff.sh: no reference ninja" >&2; exit 2; }
CASES=$PWD/harness/ninja/cases
TMP=$(mktemp -d "${TMPDIR:-/tmp}/ninja-diff.XXXXXX") || exit 2
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$TMP/cache}
trap 'rm -rf "$TMP"' EXIT
unset NINJA_STATUS
PRE='n() { "$N" "$@"; echo "rc=$?"; }
tick() { sleep 0.03; }
nerr() { "$N" "$@" 2>&1 | head -1; }'
# one run: case, tool, dir -> dir.out dir.err dir.files
run() {
  mkdir -p "$3/w"
  ( cd "$3/w" && N=$2 timeout 60 sh -c "$PRE
. '$1'" > ../out 2> ../err ); echo "status=$?" >> "$3/out"
  ( cd "$3/w" && find . \( -name .ninja_log -o -name .ninja_deps -o -name .ninja_lock \) -prune -o -type f -print | LC_ALL=C sort | while read -r f; do printf '%s %s\n' "$f" "$(cksum < "$f")"; done
    find . -name .ninja_deps | LC_ALL=C sort
    find . -name .ninja_log | LC_ALL=C sort | while read -r f; do echo "log $f"; tail -n +2 "$f" | awk -F'\t' '{h[$4]=$5} END {for (p in h) print p, h[p]}' | LC_ALL=C sort; done ) > "$3/files"
  # temp dir names and the shell's own wording differ
  for x in out err files; do sed -e "s|$3/w|DIR|g" "$3/$x" > "$3/$x.n"; done
}
pass=0; fail=0; failed=
if [ $# -gt 0 ]; then list=; for c in "$@"; do list="$list $CASES/$c.sh"; done; else list=$(ls "$CASES"/*.sh); fi
for c in $list; do
  name=$(basename "$c" .sh)
  ( ulimit -u 2000; run "$c" "$REF" "$TMP/r-$name" )
  ( ulimit -v 4000000; ulimit -u 2000; run "$c" "$DSH" "$TMP/d-$name" )
  ok=1
  for x in out err files; do cmp -s "$TMP/r-$name/$x.n" "$TMP/d-$name/$x.n" || { ok=0; [ $V = 1 ] && { echo "--- $name: $x"; diff "$TMP/r-$name/$x.n" "$TMP/d-$name/$x.n" | head -40; }; }; done
  if [ $ok = 1 ]; then pass=$((pass + 1)); else fail=$((fail + 1)); failed="$failed $name"; fi
done
echo "ninja diff: $pass/$((pass + fail)) identical${failed:+; differ:$failed}"
[ $fail = 0 ]
