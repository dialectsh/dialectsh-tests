#!/bin/bash
# SPDX-License-Identifier: MIT
# t/jq/diff.sh [-v] [BUILD] [CASEFILE...]: differential cases, dialectsh's jq (BUILD/jq, a link to dsh) against
# /usr/bin/jq (jq 1.8.2; REAL= to change). A `c` case must give the same stdout (bytes), the same exit status and
# the same "stderr empty or not"; a `u` case must fail loudly in ours (status 2 or more, "not supported" on stderr).
# Cases: c 'ARGS (shell words: flags first, then the filter, then positional words)' 'INPUT' [STDIN-IS-FILE]
# Default case files: cases.sh (from the author's Appubox jq work) and cases18.sh (jq 1.8 additions).
# Run under ulimit and timeout.
V=0; [ "$1" = -v ] && { V=1; shift; }
D=$(cd "$(dirname "$0")" && pwd)
B=${1:-$D/../../.tmp/frontends}; shift
B=$(cd "$B" && pwd)
ln -f "$B/dsh" "$B/jq" 2>/dev/null
OURS=$B/jq; REAL=${REAL:-/usr/bin/jq}
[ $# -gt 0 ] || set -- "$D/cases.sh" "$D/cases18.sh"
CF=(); for cf in "$@"; do CF+=("$(cd "$(dirname "$cf")" && pwd)/${cf##*/}"); done; set -- "${CF[@]}"
W=$(mktemp -d "${TMPDIR:-/tmp}/jqdiff.XXXXXX"); trap 'rm -rf "$W"' EXIT
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$W/cache}
cd "$W" || exit 2
printf '{"a":1}\n{"a":2}\n' > f1.json; printf '[1,2]' > f2.json; printf 'line1\nline2\n' > f3.txt
printf '.a' > prog.jq; printf '{"a":' > bad.json
pass=0; fail=0; upass=0; ufail=0
# split 'FLAGS FILTER [POSITIONAL]': flags (and their parameters) first, then the filter (the rest of the words,
# or one word when --args/--jsonargs is used, followed by positional words)
splitargs() {
  local -a w; read -ra w <<< "$1"; A=(); local i=0 n=${#w[@]} pos=0
  while [ $i -lt $n ] && [[ ${w[$i]} == -* ]]; do
    case ${w[$i]} in
      --arg|--argjson|--slurpfile|--rawfile) A+=("${w[$i]}" "${w[$((i+1))]}" "${w[$((i+2))]}"); i=$((i+3));;
      --indent) A+=("${w[$i]}" "${w[$((i+1))]}"); i=$((i+2));;
      --args|--jsonargs) A+=("${w[$i]}"); pos=1; i=$((i+1));;
      *) A+=("${w[$i]}"); i=$((i+1));;
    esac
  done
  if [ $pos = 1 ]; then A+=("${w[@]:$i}"); else [ $i -lt $n ] && A+=("${w[*]:$i}"); fi
}
# f 'ARGS...' 'INPUT': like c, but ARGS are given as separate words already (for filters with spaces and files)
runboth() {
  printf '%s' "$IN" | ( ulimit -u 2000; timeout 60 "$REAL" "$@" ) > r.out 2> r.err; rr=$?
  printf '%s' "$IN" | ( timeout 60 "$OURS" "$@" ) > o.out 2> o.err; orr=$?
}
verdict() {
  local same=0
  cmp -s r.out o.out && [ $rr = $orr ] && { [ -s r.err ] && [ -s o.err ] || { [ ! -s r.err ] && [ ! -s o.err ]; }; } && same=1
  if [ $same = 1 ]; then pass=$((pass+1))
  else fail=$((fail+1)); echo "FAIL: $1  input=$(printf %s "$IN" | head -c 80)"
    echo "  real($rr): $(head -c 200 r.out | od -An -c | tr -s ' \n' ' ' | head -c 200) err: $(head -2 r.err | tr '\n' '~')"
    echo "  ours($orr): $(head -c 200 o.out | od -An -c | tr -s ' \n' ' ' | head -c 200) err: $(head -2 o.err | tr '\n' '~')"; fi
}
c() { IN=$2; splitargs "$1"; runboth "${A[@]}"; verdict "$1"; }
f() { IN=$1; shift; runboth "$@"; verdict "$*"; }
u() {
  IN=$2; splitargs "$1"
  printf '%s' "$IN" | ( timeout 60 "$OURS" "${A[@]}" ) >/dev/null 2>o.err; local lr=$?
  if [ $lr -ge 2 ] && grep -q 'not supported' o.err; then upass=$((upass+1)); else ufail=$((ufail+1)); echo "UFAIL (not loud): $1 rc=$lr $(head -1 o.err)"; fi
}
for cf in "$@"; do . "$cf"; done
echo "identical=$pass loud-unsupported=$upass mismatches=$fail not-loud=$ufail"
[ $fail = 0 ] && [ $ufail = 0 ]
