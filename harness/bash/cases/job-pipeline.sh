# SPDX-License-Identifier: MIT
# A pipeline keeps stdin, a single asynchronous command reads /dev/null.
printf 'b\na\na\n' >input
"$BASH" -c 'sort | uniq & wait "$!"' <input
"$BASH" -c 'cat & wait "$!"' <input

trap 'echo done >/dev/null' CHLD
/usr/bin/false | /usr/bin/true
echo "${PIPESTATUS[*]}"
trap - CHLD

# The first command of a substitution still has a successor.
echo first >a
echo second >b
printf '%s\n' "$(cat a; cat b)" >words &
wait "$!"
cat <(cat a; cat b) >stream &
wait "$!"

# The job pid receives TERM after the final group has installed its handler.
echo start | {
  trap 'echo restored; exit 0' TERM
  : >ready
  for i in {1..100}; do sleep .02; done
  exit 1
} &
p=$!
while [ ! -e ready ]; do sleep .01; done
kill -TERM "$p"
wait "$p"
echo "$?"

set -o pipefail
false | { exit 0; } &
wait "$!"
echo "pipefail=$?"
false | { exec cat; } &
wait "$!"
echo "exec=$?"
(exit 4) | { exec /usr/bin/true; } &
wait "$!"
echo "external=$?"
