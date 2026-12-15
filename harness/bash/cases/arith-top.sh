# an error of the arithmetic in a subscript, or in an integer variable's assignment, is not caught by eval, source or
# a trap: the script's next line runs (under -c the shell ends, status 1; a subshell ends). Other arithmetic errors
# end the command line only. Constant errors name the whole expression (trailing blanks dropped); a builtin's
# assignment reports under its name. $1 and $! unbraced are named so when unset under set -u
d=${TMPDIR:-/tmp}/dsh-case-at.$$; mkdir -p $d
printf 'typeset -i i\ni=2#\necho src2\n' > $d/ti2.sh
printf 'echo $((2#))\necho src2\n' > $d/ti4.sh
for body in 'eval "i=2#"; echo after' 'f() { i=2#; echo inf; }; f; echo after' ". $d/ti2.sh; echo after" \
  'x=$(i=2#; echo in); echo "after [$x]"' '(i=2#; echo in); echo after' \
  'trap "i=2#; echo t" USR1; kill -USR1 $$; echo after' 'echo $((i=2#)); echo after' \
  'eval "echo \${a[2#]}"; echo after' 'eval "echo \$((2#)); echo e"; echo after' ". $d/ti4.sh; echo after"; do
  printf 'typeset -i i\n%s\necho line2\n' "$body" > $d/t.sh
  echo "-- ${body//$d/D}"; "$BASH" $d/t.sh 2>&1 | sed 's/^.*: line [0-9]*: //'; "$BASH" < $d/t.sh 2>&1 | sed 's/^.*: line [0-9]*: //'
done
for t in $'typeset -i i; eval "i=2#"; echo a\necho n' $'declare -i i=2#; echo a\necho n' $'a[2#]=1; echo a\necho n' \
  $'echo ${a[2#]}; echo a\necho n' $'echo $((a[1/0])); echo a\necho n' $'f() { local -i x=2#; echo inf; }; f; echo a\necho n' \
  $'typeset -i i; read i <<<2#; echo a\necho n' $'let "a[1/0]=1"; echo a\necho n' $'[[ a[1/0] -eq 1 ]]; echo a\necho n' \
  $'x=1/0; echo $((x)); echo a\necho n' $'echo $((1+2#)); echo a\necho n' $'echo $(( 1+08 ))' '(( 1+08 ))' '((  1+08  ))' \
  'let " 1+08 "' '(( i=2# ))' 'echo $(( 1+ ))' 'echo $((1+65#1))' \
  'set -u; echo $2' 'set -u; echo ${2}' 'set -u; echo $!' 'set -u; echo ${!}' 'set -u; v=$1' 'set -u; echo $10'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^.*: line [0-9]*: //'; echo "rc=${PIPESTATUS[0]}"
done
rm -rf $d
