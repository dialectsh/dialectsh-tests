# SPDX-License-Identifier: MIT
# Background jobs and substitutions: input kept through expansion, a nested job's input, a saved input descriptor,
# a coprocess closing its output, the EXIT trap of a final group.

# a job expands its words on the input it inherited, then its command reads /dev/null
for f in people teams; do printf 'bob\nalice\n' >"$f"; done
exec <people
sort <(sed 's/^/user-/') >next &
wait "$!" && mv next people
echo "people-bytes=$(wc -c <people)"
exec <teams
printf '%s\n' "$(sort)" >next &
wait "$!" && mv next teams
echo "teams-bytes=$(wc -c <teams)"
cat people teams
exec <people
cat >never &
wait "$!"
echo "never-bytes=$(wc -c <never)"
exec <&-

# Prefix assignments and words after an inherited DEBUG trap still see the job's input.
printf 'bob\nalice\n' >people
exec <people
NAMES=$(sort) /usr/bin/printenv NAMES >names &
wait "$!"
cat names
exec <people
set -T
trap 'echo debug >/dev/null' DEBUG
printf '%s\n' "$(sort)" >traced &
wait "$!"
trap - DEBUG
set +T
cat traced
exec <&-

# a job inside a job that has its own input: the outer job's commands read it
printf 'bob\nalice\n' >people
{ cat >log & wait "$!"; sort >next; } <people &
wait "$!" && mv next people
echo "rows=$(wc -l <people) logged=$(wc -l <log)"
while read -r name; do
  echo "$name"
  cat >log & wait "$!"
done <people >next &
wait "$!"
echo "rows=$(wc -l <next) logged=$(wc -l <log)"
TIMEFORMAT=timed
time while read -r name; do
  echo "$name"
  cat >log & wait "$!"
done <people >next &
wait "$!" && mv next people
cat people
echo "logged=$(wc -l <log)"
echo one >p
{ cat >x & wait "$!"; cat >y; } <p
printf 'foreground x=[%s] y=[%s]\n' "$(<x)" "$(<y)"

# a command substitution is not the final command of the one it expands for
echo name >header
echo alice >people
( printf '%s\n' "$(cat header; cat people)" >next ) &
wait "$!" && mv next people
cat people

# a descriptor saved from a background pipeline's input does not keep the producer writing
seq 100000 | { exec 3<&0; read -r line <&3; echo "$line"; } &
wait "$!"
echo "wait=$?"
{ echo Report; seq 100000; } | {
  exec 3<&0
  read -r header <&3
  echo "header=$header"
  while read -r row <&3; do
    if [[ $row == 10 ]]; then echo "found $row"; break; fi
  done
} &
wait "$!"
echo "wait=$?"

# a coprocess that closes its output ends the parent's read
coproc { echo ready; exec >&-; read -r reply; echo "$reply" >answer; }
p=$COPROC_PID
read -r line <&"${COPROC[0]}"
echo "$line"
cat <&"${COPROC[0]}"
echo ack >&"${COPROC[1]}"
wait "$p"
cat answer

# the EXIT trap of a group that ends a background pipeline does not run, that of a ( ) does
echo job | { trap 'echo cleanup' EXIT; read -r job; echo "$job"; } &
wait "$!"
echo job | ( trap 'echo subcleanup' EXIT; read -r job; echo "$job" ) &
wait "$!"

# A standalone job keeps its outer redirects through EXIT. Inner redirects end with their command.
( trap 'echo finished' EXIT; echo building ) >app.log &
{ trap 'echo finished' EXIT; echo testing; { echo detail; } >detail.log; } >test.log &
wait
cat app.log test.log detail.log
