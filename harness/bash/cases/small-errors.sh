# posix mode: an expansion error ends -c with 127 (a script: 1); return outside a function is a special builtin's
# error. shopt: -- ends options, --x is an invalid option. jobs N: a warning, then %N. printf: a conversion cut off by
# the end. read -t: a decimal (a negative one refused). A low open-files limit: files cannot be opened
d=${TMPDIR:-/tmp}/dsh-case-se.$$; mkdir -p $d
printf 'echo $((09))\necho n\n' > $d/p1.sh; printf 'return 1\necho n\n' > $d/p2.sh
for m in "" --posix; do
  for t in 'echo $(( 09 )); echo a' 'return 1; exit 0' $'echo $((\n 1+ ))' $'echo $((\t1+ ))' 'shopt --set x' \
    'shopt --x; echo $?' 'shopt -- -x; echo $?' 'jobs 1x' 'jobs 0' 'sleep 1 & [ "$(jobs -p 1)" = $! ] && echo same; kill $!' \
    'printf "%z" 42' 'printf "%-z" 42' 'printf "a%"' 'printf "%h" 1' 'printf "%y" 1'; do
    echo "-- $m $t"; "$BASH" $m -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "rc=${PIPESTATUS[0]}"
  done
  "$BASH" $m $d/p1.sh 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "rc=${PIPESTATUS[0]}"
  "$BASH" $m $d/p2.sh 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "rc=${PIPESTATUS[0]}"
done
for v in .5 5. +1 0x1 " 1" "1 " . "" 1.2.3 0 -0 00.5 -0.5 1e1; do
  printf '[%s] ' "$v"; "$BASH" -c 'read -t "$1" </dev/null; echo $?' _ "$v" 2>&1 | sed 's/^[^:]*: line [0-9]*: //' | paste -sd'|'
done
for n in 0 3 5; do for r in 'echo hi >/dev/null' 'echo hi 5>/dev/null' 'exec 5<&0' 'cat </dev/null'; do
  printf 'n=%s %s => ' $n "$r"; "$BASH" -c "ulimit -n $n; $r" 2>&1 | sed 's/^[^:]*: line [0-9]*: //' | paste -sd'|'
done; done
rm -rf $d
