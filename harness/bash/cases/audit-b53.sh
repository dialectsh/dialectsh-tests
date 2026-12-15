# read's leading
# non-blank delimiters for one name, an escaped blank before a final delimiter, its status for a destination that
# fails, a[*]; printf's output before a diagnostic, its number wording, balanced %(...)T, an element through a
# nameref; set -e in DEBUG and RETURN traps, a DEBUG handler function's RETURN, trap -p and trap - of a hidden trap,
# $BASH_COMMAND in a sourced file's RETURN trap
"$BASH" -c 'IFS=$'"'"'\r'"'"' read -r x <<< $'"'"'\rX'"'"'; printf '"'"'%q\n'"'"' "$x"; IFS=$'"'"'\r'"'"' read -r x <<< $'"'"'\rX\rY'"'"'; printf '"'"'%q\n'"'"' "$x"; IFS=$'"'"'\v'"'"' read -r x <<< $'"'"'\vX\v'"'"'; printf '"'"'%q\n'"'"' "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS='"'"' ,'"'"' read last <<< '"'"'ab,\ '"'"'; echo "<$last>"; IFS='"'"' ,'"'"' read last <<< '"'"'ab, '"'"'; echo "<$last>"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly -a a=(keep); declare -n ref=a; declare -A map; k=; for n in '"'"'a[0]'"'"' ref '"'"'map[$k]'"'"'; do read "$n" tail <<< '"'"'x y'"'"' 2>/dev/null; printf '"'"'%s <%s>\n'"'"' "$?" "${tail-unset}"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(keep); read '"'"'a[*]'"'"' <<< x; echo $? $a; declare -A m; read '"'"'m[*]'"'"' <<< y; echo $? ${m[*]}; read -n 0x10 v <<< z; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'A\n%d'"'"' bad 2>&1; echo; printf '"'"'a\nb%s\nc%dd\n'"'"' X q 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%.*s|%d|%g\n'"'"' '"'"' 09'"'"' x '"'"' 08'"'"' -0xffz; printf '"'"'%d|%d\n'"'"' 09 0x1z
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'TZ=UTC printf '"'"'%(%Y (%Z))T|%((%Y))T|%(a(b)c)T\n'"'"' 0 0 0; printf '"'"'%(a)(b)T|\n'"'"' 0
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(old); f(){ local -n r=a; g; }; g(){ local -a a; printf -v '"'"'r[0]'"'"' X; r[1]=Y; echo "${a[*]-empty}"; }; f; echo "${a[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'false; echo survived'"'"' DEBUG; : || :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -eT; trap false RETURN; f(){ :; }; if f; then echo after; fi
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -T; d(){ :; }; trap '"'"'echo R'"'"' RETURN; trap d DEBUG; :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap -p DEBUG; trap -p RETURN; trap - DEBUG RETURN; }; trap '"'"'echo D'"'"' DEBUG; trap '"'"'echo R'"'"' RETURN; f; trap -p DEBUG RETURN
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap '"'"'echo E'"'"' DEBUG; trap - DEBUG; }; trap '"'"'echo D'"'"' DEBUG; f; :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo "$BASH_COMMAND"'"'"' RETURN; . /dev/null; source /dev/null a b
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
