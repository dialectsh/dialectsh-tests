# in double quotes or a here-document, the
# double quotes inside the word of ${x-word} (- = ? + and :) are dropped before it is read: "${x:-"$a"_b}" is $a_b
"$BASH" -c 'b=1; b_=2; bf=3; bfg=4; echo "${x:-"$b"_}" "${x:-"$b""f"}" "${x:-"$b""f"g}" "${x:-"$b"/f}" "${x:-"$b"}"; echo ${x:-"$b"_}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'b=1; b_f=A; echo "${x=$b"_f"}"; echo "$x"; echo "${y:-"a}b"}" "${y:-"a b"c}" "${y:-"*"}" "${y:-"\$z"}" "${y:-"`echo a`"b}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'base=log; base_file=archive; cat <<E
${name:-"$base"_file}|${name:-"${base}"_file}|"$base"_x
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=:; set -- a b; echo "${x:-"$*"}" "${x:-"$@"}"; set -- "a  b"; ( echo "${x?"$1"}" ) 2>&1; f(){ echo "${x:-"$b"_}"; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; b=1; b_=2; echo "${x:-"$b"_}"; x=ab; echo "${x:1:"1"}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
