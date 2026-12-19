#!/bin/sh
# SPDX-License-Identifier: MIT
# Opt-in measurement: CPython 3.13.18 Lib/test modules (cpython-libtest/) on the experimental Python frontend.
#   sh ci/python-libtest.sh DIALECTSH-DEV-BUILD-DIR-OR-BINARY [RESULTS-DIR] [run-libtest.py options]
# Runs every module of tools/libtest/MODULES.txt as `-m unittest` on dialectsh --dialect python and, as a check of
# the test.support shim, on CPython (CPYTHON_REF, else python3.13, else python3). Each run has its own working
# directory, `ulimit -v 4000000; ulimit -u 9000` and a 300 s timeout. This is a measurement, not a gate: the exit
# status is 0 whenever the table was written. Compare with golden/PYTHON-LIBTEST.json.
set -eu
here=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
build=${1:?usage: sh ci/python-libtest.sh DIALECTSH-DEV-BUILD-DIR-OR-BINARY [RESULTS-DIR] [options]}
shift
results="$here/results/python-libtest"
case ${1:-} in ''|-*) ;; *) results=$1; shift;; esac
python3 -I "$here/tools/verify-origins.py" >/dev/null
mkdir -p "$results"
results=$(mktemp -d "$results/run.XXXXXXXX")
echo "python-libtest: results in $results" >&2
exec python3 -I "$here/tools/libtest/run-libtest.py" --dsh "$build" --out "$results" "$@"
