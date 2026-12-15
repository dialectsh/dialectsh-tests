# wait takes its operands in order: one that names nothing is told where it stands (1 for a word that is no pid,
# 127 for a pid or job not ours); the last one's status is wait's. With -n, those are told first and left out (a
# word with a warning), and nothing left is 127. -p: unset first, then each operand sets it (or unsets it)
for t in 'wait bad; echo st=$?' 'wait -n bad; echo st=$?' 'wait -n 999999 bad; echo $?' 'wait -n 1x; echo $?' \
  'wait bad 999999; echo $?' 'wait 999999 bad; echo $?' 'wait %9 bad; echo $?' 'wait -f bad; echo $?' \
  'sleep 0.1 & wait bad $!; echo $?' 'sleep 0.2 & wait -n bad $!; echo $?' 'sleep 0.2 & wait -n 999999 $!; echo $?' \
  'v=5; wait -p v -n; echo ${v-unset}' 'v=5; wait -p v -n bad; echo ${v-unset}' 'v=5; wait -p v 999999; echo ${v-unset}' \
  'sleep 0.1 & p=$!; wait -p v $p 999999; echo ${v-unset}' 'sleep 0.1 & p=$!; wait -p v 999999 $p; [ $v = $p ] && echo set' \
  'readonly v; wait -p v -n; echo $?'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
done
