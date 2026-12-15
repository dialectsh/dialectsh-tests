#!/bin/bash
# SPDX-License-Identifier: MIT
set -eu
umask 022
ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
ulimit -v 4000000
ulimit -u 2000
export TMPDIR="$ROOT/.tmp"
mkdir -p "$TMPDIR"
exec nice -n 10 python3 -I "$ROOT/harness/run.py" "$@"
