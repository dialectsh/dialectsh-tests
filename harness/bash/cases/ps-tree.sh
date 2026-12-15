# ps -Ao pid,ppid,args: background work is found among the descendants of $$ (bats --timeout walks this tree)
sleep 3 & sp=$!
( sleep 3 ) &
desc() {
  local -a kids=("$1") row; local found=0
  { read -r _
    while read -ra row; do
      for k in "${kids[@]}"; do if [[ ${row[1]} == "$k" ]]; then kids+=("${row[0]}"); [[ ${row[*]:2} == *"sleep 3"* ]] && ((found++)); break; fi; done
    done; } < <(ps -Ao pid,ppid,args)
  echo "sleeps under \$\$: $found"
}
desc $$
x=$(ps -Ao pid,ppid,args | awk -v b="$BASHPID" '$2 == b && /ps -Ao/' | wc -l); echo "ps child of the substitution: $x"
ps -Ao pid,ppid | head -1
kill $sp; kill %2; wait 2>/dev/null; echo done
