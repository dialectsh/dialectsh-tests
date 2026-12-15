#!/bin/sh
# SPDX-License-Identifier: MIT
# Statistics include commands and manifest evaluations before each restart.
cat >build.ninja <<'E'
rule regen
  command = cp template build.ninja
  generator = 1
build build.ninja: regen template
rule touch
  command = touch $out; echo $${DSH_NINJA_STATS-unset}
build app: touch
E
cp build.ninja template
touch -t 202001010000 build.ninja
stats() {
  "$N" -d stats >stats-output
  echo "rc=$?"
  awk '/^\[/ || /^unset$/ {print}
    /^manifest eval[[:space:]]/ {print "manifest", $3}
    /^\.ninja parse[[:space:]]/ {print "manifest", $3}
    /^command[[:space:]]/ || /^FinishCommand[[:space:]]/ {print "command", $2}' stats-output
  rm stats-output
}
stats
stats
# A second regeneration must retain the first one's statistics too.
cat >template <<'E'
rule regen
  command = cp final build.ninja
  generator = 1
build build.ninja: regen always
build always: phony
rule touch
  command = touch $out; echo $${DSH_NINJA_STATS-unset}
build app: touch
E
cat >final <<'E'
rule touch
  command = touch $out; echo $${DSH_NINJA_STATS-unset}
build app: touch
E
touch -t 202001010000 build.ninja
rm app
stats
