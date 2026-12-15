#!/bin/sh
# SPDX-License-Identifier: MIT
# The compatibility job, as the dialectsh repository's CI runs it and as a local rehearsal runs it:
#   sh PATH/TO/dialectsh-tests/ci/compat.sh DIALECTSH-BUILD-DIR-OR-BINARY [RESULTS-DIR]
# The host needs what ci/deps-debian.sh installs (Debian or Ubuntu; run that first, as root).
# 1. verify every imported file against its ORIGIN.toml and MANIFEST.json (offline);
# 2. run every suite but the build suites against the recorded reference observations (golden mode);
#    bats-core runs one driver file at a time: each of its files is one case under the 60-second limit, and
#    bats_pipe.bats or parallel.bats, which start many processes each, exceed it when four of them share a
#    4-CPU runner;
# 3. run the build suites (make-real, ninja-real, ninja-cases) live: their output is the host compiler's, CMake's
#    and binutils' as much as make's or ninja's, so they compare dialectsh with the pinned GNU make and ninja
#    releases (ci/reference-sources.toml, fetched and checked by SHA256 on first use) on this host's toolchain;
# 4. fail only on a regression against golden/BASELINE.json: a new or changed failure, a changed case count,
#    a missing suite or a harness error. Known gaps (golden/BASELINE.json, explained in KNOWN.md) stay visible
#    in the summary but do not fail the job.
# Raw counts and per-case details land in RESULTS-DIR (default: results/compat in this checkout).
set -u
here=$(cd -- "$(dirname -- "$0")/.." && pwd)
[ $# -ge 1 ] || { echo "usage: $0 DIALECTSH-BUILD-DIR-OR-BINARY [RESULTS-DIR]" >&2; exit 2; }
dsh=$1
results=${2:-$here/results/compat}
live="make-real ninja-real ninja-cases"
serial="bats-core"
refs=${COMPAT_REFERENCES:-$here/.tmp/references}
mkdir -p "$results"
python3 -I "$here/tools/verify-origins.py" || exit 1
python3 -I "$here/tools/install-references.py" --prefix "$refs" --only make ninja >/dev/null || exit 1
set --
for s in $("$here/run.sh" --list | sed 's/:.*//'); do
  case " $live $serial " in *" $s "*) ;; *) set -- "$@" --suite "$s";; esac
done
"$here/run.sh" --dsh "$dsh" --golden "$@" --summary "$results/golden.jsonl" >/dev/null
g=$?
set --; for s in $serial; do set -- "$@" --suite "$s"; done
"$here/run.sh" --dsh "$dsh" --golden --jobs 1 "$@" --summary "$results/serial.jsonl" >/dev/null || g=1
set --; for s in $live; do set -- "$@" --suite "$s"; done
GNU_MAKE=$refs/bin/make NINJA_REF=$refs/bin/ninja "$here/run.sh" --dsh "$dsh" --live "$@" --summary "$results/live.jsonl" >/dev/null
echo "compat: raw run exit $g golden, $? live (known gaps count as failures there); gating on the baseline"
cat "$results/golden.jsonl" "$results/serial.jsonl" "$results/live.jsonl" > "$results/summary.jsonl"
python3 -I "$here/tools/check-regressions.py" --summary "$results/summary.jsonl"
