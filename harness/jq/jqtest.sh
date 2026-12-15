#!/bin/sh
# SPDX-License-Identifier: MIT
# t/jq/jqtest.sh [-v] [BUILD] [FILE.test...]: jq 1.8's own test files (tests/, copied from jq 1.8.2, MIT: COPYING)
# on dialectsh's jq engine; prints "NAME: P of N tests passed" per file. -v lists the failures.
# Default files: tests/{jq,onig,base64,uri,optional}.test. Run under ulimit and timeout.
V=0; [ "$1" = -v ] && { V=1; shift; }
D=$(cd "$(dirname "$0")" && pwd)
B=${1:-$D/../../.tmp/frontends}; [ $# -gt 0 ] && shift
[ $# -gt 0 ] || set -- "$D"/../../jq-1.8.2/tests/jq.test "$D"/../../jq-1.8.2/tests/onig.test "$D"/../../jq-1.8.2/tests/base64.test "$D"/../../jq-1.8.2/tests/uri.test "$D"/../../jq-1.8.2/tests/optional.test
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-/tmp/jqtest-cache.$$}
for f in "$@"; do JQTEST_V=$V JQTEST_FILE=$f "$B/dsh" --dialect lua "$D/jqtest.lua"; done
