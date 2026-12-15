# local over a temporary assignment (v=t cmd): the local starts with its value whether the assignment is the
# function's own, an eval's or source's around the call, or a calling function's; one made in the function
# itself (v=t eval 'local v') ends with the eval; the function's return never leaves the temporary value behind.
# In posix mode eval's assignments stay, and are its temporary ones while it runs
for m in "" --posix; do
  for t in 'f(){ local v; echo "[${v-u}]"; }; v=g; v=t f; echo $v' 'f(){ local v; echo "[${v-u}]"; v=z; }; v=g; v=t eval f; echo $v' \
    'f(){ local v; echo "[${v-u}]"; }; v=t eval f; echo ${v-u}' 'f(){ local v; echo "[${v-u}]"; v=q; }; g(){ f; echo $v; }; v=t g; echo $v' \
    'f(){ local v; echo "[${v-u}]"; }; v=t source /dev/stdin <<<f' 'f(){ v=t eval "local v; echo \${v-u}; v=w"; echo ${v-u}; }; v=g; f; echo $v' \
    'f(){ local v=l1; v=t2 eval "local v=l2; echo \$v"; echo $v; }; f' 'f(){ local v=l1; v=t2 eval "unset v; echo \${v-u}"; echo ${v-u}; }; f' \
    'f(){ local -x v; env | grep ^v=; }; v=t eval f' 'f(){ local v; echo "[${v-u}]"; }; v=t eval :; f' 'v=t eval "v=w"; echo ${v-u}'; do
    echo "-- $m $t"; "$BASH" $m -c "$t" 2>&1; done
  t='f(){ local v=l1; v=t2 eval "local v=l2; (unset v; echo \${v-u}); unset v; echo \${v-u}"; echo $v; }; v=g; f'
  [ -z "$m" ] && { echo "-- $t"; "$BASH" -c "$t" 2>&1; }
done
# PIPESTATUS: empty until a command has completed; a pipeline's statuses readable until the next command
# completes; eval and a function give their own status; ! keeps the command's status
for t in 'echo [${PIPESTATUS[@]}]; declare -p PIPESTATUS' 'f(){ echo [${PIPESTATUS[@]}]; }; f' 'x=1; echo [${PIPESTATUS[@]}]' \
  'true|false; declare -p PIPESTATUS' 'eval "true|false"; echo ${PIPESTATUS[@]}' 'f(){ true|false; }; f; echo ${PIPESTATUS[@]}' \
  '! true; echo ${PIPESTATUS[@]} $?' '! (exit 3); echo ${PIPESTATUS[@]} $?' '(true|false); echo ${PIPESTATUS[@]}' \
  'if true|false; then :; fi; echo ${PIPESTATUS[@]}' 'true|false; echo ${PIPESTATUS[@]} >/dev/null; echo ${PIPESTATUS[@]}'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; done
