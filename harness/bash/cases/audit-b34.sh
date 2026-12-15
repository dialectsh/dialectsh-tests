# printf's wording for an invalid
# number (octal only for 0 and a digit), nan(chars), no range error for an invalid number; printf -v and read
# into an unset nameref with an empty value fail softly; a bad negative subscript leaves a scalar alone; a
# function or . called after set -- in a file sourced with arguments; source from PATH takes a device; a syntax
# error in a sourced file in posix mode; return in a file sourced by a trap; read -t on a file; read's blanks
"$BASH" -c 'printf '"'"'%d\n'"'"' 0z 0- 00z 0 -0.5 -09 +07.5 0.5 09 2>&1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%g\n'"'"' 0z 00z -09x 0x1g 0.5e 0e1x '"'"'nan(a_1)'"'"' '"'"'nan(-)'"'"' '"'"'nan()'"'"' 1e5000x 09x '"'"'NaN(x)y'"'"' 2>&1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r; printf -v r "%s" || echo handled; echo end; declare -n q; read q <<< "" || echo h; echo end2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=old; printf -v "a[-2]" x 2>&1; echo $?; declare -p a; b=old; read "b[-2]" <<< x 2>&1; echo $?; declare -p b; c=old; c[-1]=x; declare -p c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for body in '"'"'set -- keep; f'"'"' '"'"'f; set -- keep'"'"' '"'"'set -- keep; . /dev/null'"'"' '"'"'. /dev/null; set -- keep'"'"' '"'"'set -- keep; (f)'"'"' '"'"'set -- keep; g'"'"' '"'"'set -- keep; shift'"'"' '"'"'shift'"'"' '"'"'set -- keep; . /dev/null zz; echo "[$*]"'"'"' '"'"'g; echo "[$*]"'"'"'; do
  set -- outer; f(){ :; }; g(){ set -- gg; }; . /dev/stdin arg <<< "$body"; echo "$*"
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; PATH=/dev; . null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for body in '"'"'echo $('"'"' '"'"'echo "abc'"'"' '"'"'echo ('"'"' '"'"'echo ${'"'"' '"'"'echo $(('"'"' '"'"'echo `x'"'"'; do
  "$BASH" --posix -c ". /dev/stdin <<< '"'"'$body'"'"' 2>/dev/null; echo after \$?"; echo "rc=$?"
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" --posix -c ". /dev/stdin <<< '"'"'a=('"'"' 2>/dev/null; echo after"; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap ". /dev/stdin <<< \":; return\"; echo \"\$?\"" ERR; false; trap - ERR
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=$'"'"'\r'"'"' read -r x <<< $'"'"'\ra\rb'"'"'; printf '"'"'%s %q\n'"'"' "$?" "$x"; IFS=$'"'"'\r'"'"' read -r x y <<< $'"'"'\ra\r\rb\r'"'"'; printf '"'"'%s %q %q\n'"'"' "$?" "$x" "$y"; IFS=$'"'"'\v'"'"' read -r a <<< $'"'"'\va\v\vb\v'"'"'; printf '"'"'%q\n'"'"' "$a"; IFS=$'"'"' \r'"'"' read -r a <<< $'"'"' \ra\r '"'"'; printf '"'"'%q\n'"'"' "$a"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'seq 1 300 > rt.txt; read -r -t .000001 -N100 x < rt.txt; echo "$? ${#x}"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
# An explicit return leaves the source command visible to the caller's ERR trap.
printf 'return 64\n' > settings.sh
"$BASH" -c 'set -e; trap "echo failed:\$BASH_COMMAND" ERR; source ./settings.sh'
echo "rc=$?"
# A zero timeout probes the file without consuming input. A positive timeout leaves the line intact.
printf '%04096d\nnext\n' 1 > ids
exec 3< ids
x=old; read -u 3 -t 0 x; echo "$? $x"
IFS= read -u 3 -rt .000001 x; echo "$? ${#x}"
read -u 3 x; echo "$? $x"
exec 3<&-
