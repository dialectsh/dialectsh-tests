#!/bin/sh
# SPDX-License-Identifier: MIT
# Opt-in suites for the experimental Python frontend (--dialect python). Release builds and the public export
# have no Python frontend, so ci/compat.sh and golden/BASELINE.json leave these suites out.
#   sh ci/python.sh [--extended] DIALECTSH-DEV-BUILD-DIR-OR-BINARY [RESULTS-DIR]
# A development build (proto/build) loads its Lua runtime from the sibling proto/lib; it is staged with
# --dsh-lib and --dsh-lua. The original zero-gap gate stays independent of the extended selection.
set -eu
here=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
extended=no
if [ "${1:-}" = --extended ]; then
    extended=yes
    shift
fi
build=${1:?usage: sh ci/python.sh [--extended] DIALECTSH-DEV-BUILD-DIR-OR-BINARY [RESULTS-DIR]}
results=${2:-"$here/results/python"}
if [ -d "$build" ]; then dir=$build; else dir=$(dirname -- "$build"); fi
set --
if [ -f "$dir/../lib/runtime.lua" ]; then
    set -- --dsh-lib "$dir/../lib"
    if [ -d "$dir/../lib/clitools" ]; then set -- "$@" --dsh-lua "$dir/../lib/clitools"; fi
fi
python3 -I "$here/tools/verify-origins.py" >/dev/null
mkdir -p "$results"
results=$(mktemp -d "$results/run.XXXXXXXX")
echo "python: results in $results" >&2

check_suites() {
    baseline=$1
    summary=$2
    shift 2
    status=0
    "$here/run.sh" --dsh "$build" "$@" --golden --summary "$summary" >/dev/null || status=$?
    if [ "$status" -gt 1 ]; then exit "$status"; fi
    echo "python: raw runner status $status, checking $baseline" >&2
    python3 -I "$here/tools/check-regressions.py" --summary "$summary" \
        --baseline "$here/golden/$baseline"
}

check_suites PYTHON-BASELINE.json "$results/summary.jsonl" "$@" \
    --suite python-cpython --suite python-micropython
if [ "$extended" = yes ]; then
    mkdir -p "$results/extended"
    check_suites PYTHON-EXTENDED-BASELINE.json "$results/extended/summary.jsonl" "$@" \
        --suite python-cpython-extended
fi
