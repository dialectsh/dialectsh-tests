#!/bin/sh
# SPDX-License-Identifier: MIT
# dsh-just against just 1.59 (spec/12-just.md): the corpus (difftest.py), features, errors and the command line with
# recipes really run (featuretest.py), and what is outside the subset (unsupported.py). All runs in temp dirs.
# usage: sh t/just/run.sh [build-dir] [corpus|features|unsupported]...
here=$(cd "$(dirname "$0")" && pwd)
b=$(cd "${1:-$here/../../.tmp/frontends}" && pwd); [ $# -gt 0 ] && shift
ours=$b/dsh-just
ref=${JUST_REF:-/usr/bin/just}
[ -x "$ours" ] || { echo "no $ours (./build.sh makes it)"; exit 2; }
[ -x "$ref" ] || { echo "no reference just at $ref (JUST_REF=...)"; exit 2; }
"$ref" --version | grep -q '^just 1\.59\.' || echo "warning: the reference is $("$ref" --version), the cases are for 1.59"
what=${*:-features unsupported}
rc=0
for w in $what; do
  case $w in
    corpus) echo "owner corpus intentionally excluded; supply owner material separately in production" >&2; rc=2 ;;
    features) python3 -I "$here/featuretest.py" "$ref" "$ours" "$here/features" "$here/errors" "$here/cli" || rc=1 ;;
    unsupported) python3 -I "$here/unsupported.py" "$ours" "$ref" "$here/unsupported" || rc=1 ;;
    *) echo "unknown part $w"; exit 2 ;;
  esac
done
exit $rc
