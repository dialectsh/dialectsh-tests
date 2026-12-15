#!/bin/sh
# SPDX-License-Identifier: MIT
# t/ninja/unsupported.sh: what dialectsh-ninja does not do fails loudly: status 1, "unsupported:" on stderr, no command run
cd "$(dirname "$0")/../.." || exit 2
N=$PWD/.tmp/frontends/dialectsh-ninja
T=$(mktemp -d "${TMPDIR:-/tmp}/ninja-unsup.XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$T/cache}
pass=0; fail=0
# check NAME MANIFEST ARGS...: the manifest's rule touches ran.txt
check() {
  name=$1; m=$2; shift 2
  rm -rf "$T/w"; mkdir -p "$T/w"; printf '%b' "$m" > "$T/w/build.ninja"
  (cd "$T/w" && ulimit -v 4000000 && ulimit -u 2000 && timeout 60 "$N" "$@" > out 2> err; echo $? > st)
  if [ "$(cat "$T/w/st")" = 1 ] && grep -q 'unsupported:' "$T/w/err" && [ ! -e "$T/w/ran.txt" ]; then pass=$((pass + 1))
  else fail=$((fail + 1)); echo "BAD $name: status $(cat "$T/w/st"), $(head -1 "$T/w/err")"; fi
}
R='rule r\n  command = touch ran.txt $out\n'
check dyndep "${R}build a: r || dd\n  dyndep = dd\nbuild dd: phony\n"
check deps-msvc "${R}  deps = msvc\nbuild a: r\n"
check load "${R}build a: r\n" -l 4
check debug-mode "${R}build a: r\n" -d nostatcache
check warn-flag "${R}build a: r\n" -w dupbuild=warn
check tool-browse "${R}build a: r\n" -t browse
check tool-deps "${R}build a: r\n" -t deps
check tool-inputs "${R}build a: r\n" -t inputs a
check tool-missingdeps "${R}build a: r\n" -t missingdeps
check tool-rules "${R}build a: r\n" -t rules

# what ninja cannot show: the session's policy, a command that cannot start, the --dialect entry point.
# other NAME STATUS TEXT MANIFEST CMD...: CMD runs in a fresh dir with the manifest; its status and TEXT in its output
other() {
  name=$1 want=$2 pat=$3 m=$4; shift 4
  rm -rf "$T/w"; mkdir -p "$T/w"; printf '%b' "$m" > "$T/w/build.ninja"
  (cd "$T/w" && ulimit -v 4000000 && ulimit -u 2000 && timeout 60 "$@" > out 2>&1; echo $? > st)
  if [ "$(cat "$T/w/st")" = "$want" ] && grep -q -- "$pat" "$T/w/out"; then pass=$((pass + 1))
  else fail=$((fail + 1)); echo "BAD $name: status $(cat "$T/w/st"), $(head -3 "$T/w/out")"; fi
}
# a cooperative policy that denies opening, writing and removing files named keep*
P=$T/pol.lua
echo 'R.cooperative=true R.hooks[1]=function(S,ev) if ev.kind=="open" and ev.path:match("keep") then return {deny=true} end if ev.kind=="exec" and ev.argv[1]=="rm" then for _,x in ipairs(ev.argv) do if x:match("keep") then return {deny=true} end end end end' > "$P"
other policy-include 1 "loading 'keep.ninja': denied by policy" "include keep.ninja\n" \
  sh -c 'printf "rule r\n  command = true\n" > keep.ninja; DSH_POLICY="$1" "$2"' - "$P" "$N"
other policy-rspfile 1 "keep.rsp: denied by policy" "rule r\n  command = touch ran.txt\n  rspfile = keep.rsp\n  rspfile_content = x\nbuild a: r\n" \
  env DSH_POLICY="$P" "$N"
other policy-clean 1 "remove(keep.o): denied by policy" "rule r\n  command = touch \$out\nbuild keep.o: r\n" \
  sh -c 'touch keep.o; DSH_POLICY="$1" "$2" -t clean; st=$?; [ -f keep.o ] && exit $st' - "$P" "$N"
other policy-cleandead 1 "remove(keep.o): denied by policy" "rule r\n  command = touch \$out\nbuild keep.o: r\n" \
  sh -c '"$2" >/dev/null && printf "rule r\n  command = touch \$out\n" > build.ninja && DSH_POLICY="$1" "$2" -t cleandead' - "$P" "$N"
other start-fails 1 "FAILED: \[code=1\] a" "rule r\n  command = touch ran.txt\nbuild a: r\n" \
  env TMPDIR=/nonexistent "$N"
other dialect-regen 0 "touch a" "rule gen\n  command = cp src.ninja build.ninja\n  generator = 1\nbuild build.ninja: gen src.ninja\nrule r\n  command = touch \$out\nbuild a: r\n" \
  sh -c 'cp build.ninja src.ninja; sleep 0.02; touch src.ninja; "$1" --dialect ninja build.ninja -j1 && [ -f a ]' - "$PWD/build/dsh"
echo "ninja unsupported: $pass/$((pass + fail))"
[ $fail = 0 ]
