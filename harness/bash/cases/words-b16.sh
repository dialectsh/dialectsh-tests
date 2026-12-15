# command substitution and word expansion: $(< word) as a redirection word, PIPESTATUS after a subshell,
# a redirected pipeline subshell, ${ } errexit/NUL/REPLY export/posix $?, ${x:-<(:)}, empty ${| }, export v={a,b}, IFS
# delimiters across expansions, "$@" in a case pattern, ~ after = in [[ ]] and a[$i]=, here-string join, ~ via nameref
cd /tmp || exit 1
"$BASH" -c 'x=$(< /dev/nul[l])
printf '"'"'%s:<%s>\n'"'"' "$?" "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false | true
(exit 7)
printf '"'"'%s:%s\n'"'"' "$?" "${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c ': | (printf '"'"'%s\n'"'"' "$BASH_SUBSHELL") 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set +e
x=${ set -e; :; }
false
echo alive
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=${ printf '"'"'a\0b\n\n'"'"'; }; printf '"'"'%s\n'"'"' "${#x}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export REPLY=outer
x=${| REPLY=inner; /usr/bin/printenv REPLY || echo unexported; }
printf '"'"'%s:%s\n'"'"' "$x" "$REPLY"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset input
case ${input:-<(:)} in
    /dev/fd/*) echo expanded ;;
    *) echo literal ;;
esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'if false; then x=`if`; fi
echo alive
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix
false
x=${ return 7; } y=$?
printf '"'"'%s:%s\n'"'"' "$y" "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=${| }
printf '"'"'<%s>:%s\n'"'"' "$x" "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export v={one,two}; printf %s "$v"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'p='"'"' /dev/null '"'"'; { v=$(< $p); } 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS='"'"' :'"'"'; set -- a :b; for w in $@; do printf '"'"'<%s>'"'"' "$w"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- a b; case a in "$@") printf hit;; *) printf miss;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; [[ path=~ == path=/h ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS='"'"' :'"'"'; a='"'"'x '"'"'; b='"'"' :y'"'"'; printf '"'"'<%s>'"'"' $a$b
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -f; HOME=/h; i=0; printf %s a[$i]=~/bin
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=:; set -- aa ab; cat <<< "${@#a}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'h=/abc; d=/prev; declare -n HOME=h OLDPWD=d; printf '"'"'<%s>'"'"' ~ ~-
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
