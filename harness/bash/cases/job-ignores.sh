# A job can replace or reset an ignore installed by its parent shell.
trap '' TERM
(
  trap 'echo stopped; exit 0' TERM
  : >ready
  for ((i=0; i<40; i++)); do sleep 0.05; done
  echo missed
) &
pid=$!
while [ ! -e ready ]; do sleep 0.01; done
kill -TERM "$pid"
wait "$pid"
echo joined "$?"

(trap - TERM; kill -TERM "$BASHPID"; echo missed) &
wait "$!"
echo reset "$?"

# In a fresh shell the same ignore was present on entry.
bash -c 'trap "echo caught" TERM; kill -TERM "$BASHPID"; echo alive'
bash -c 'trap - TERM; (trap "echo caught" TERM; kill -TERM "$BASHPID"; echo alive)'
