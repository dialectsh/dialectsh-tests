# without job control a background job reads /dev/null, unless standard input was redirected for it: by the job
# itself (any stage of it), or by a compound command or function definition around it; a call's redirections do
# not count, and a subshell starts over (its own redirections count)
for t in '{ cat & wait; } <&0' '{ cat & wait; } </dev/stdin' 'cat & wait' '{ cat & } <&0; wait' '(cat &) <&0; wait' \
  'cat <&0 & wait' 'f() { cat & wait; }; f <&0' 'exec 0</dev/stdin; cat & wait' 'cat <&0 | cat & wait' \
  'cat | cat <&0 & wait' '{ cat; } <&0 & wait' '{ cat & wait; } 3<&0' 'f() { cat & wait; } <&0; f' \
  '{ (cat &); wait; } <&0' '{ { cat & } ; wait; } <&0' 'x=$(cat &) <&0; echo "[$x]"' \
  '{ x=$(cat & wait); echo "[$x]"; } <&0' 'true && cat <&0 & wait'; do
  printf '%s => ' "$t"; echo yes | "$BASH" -c "$t" 2>&1 | paste -sd'|'
done
