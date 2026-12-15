# leading dots and pattern components,
# [:word:], globstar and unreadable directories, $( ) and ${ } bodies in command position, ${ } PIPESTATUS and
# break, wait for process substitutions, regex and $'\u' under C, locales not installed, arithmetic base and **
# messages, nounset names through references, the hash order and alias listing of non-ASCII names (signed chars),
# here-documents: "$*" in their substitutions, BASH_COMMAND with bodies, declare -f in conditions and && lists,
# quoted delimiters, "..." in ${ } words, $'' in their $( ), herestring tildes, nameref IFS, {var} order, LINENO
"$BASH" -c 'touch .a .bb a b; echo ? ?? [.]* [!x]*; shopt -s dotglob; echo ?; shopt -u dotglob; shopt -u globskipdots; echo .*; echo .?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'touch .a a_b x; echo [[:word:]]*; echo \.*; echo [\.]*
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mkdir -p d/e; touch d/e/f; chmod 0 d/e; shopt -s globstar; echo d/**; echo d/**/; chmod 755 d/e
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob
touch .x .y z; echo @(.x|z); echo .@(x|y); echo !(z)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'touch l; shopt -s failglob; echo l[i/b] 2>&1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(case a in a) echo in;; esac); echo $x; y=${ case b in b) echo fs;; esac; }; echo $y
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ echo ${ echo x; }abc; }; f; v=~${ :; }; echo "$v" | grep -c /
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false | true; x=${ echo "${PIPESTATUS[@]}"; }; echo "$x / ${PIPESTATUS[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in 1; do [[ ${ break; } ]]; echo after; done; echo out
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(echo <(:) >/dev/null); wait; echo $?; sleep 0.1 & wait; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; : <(exit 3); wait $!; echo $?; wait $! 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C; [[ $'"'"'\xc3\xa9'"'"' =~ ^.$ ]]; echo $?; [[ $'"'"'\xc3\xa9'"'"' =~ ^..$ ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; [[ $'"'"'\xc3\xa9'"'"' =~ ^.$ ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C; v='"'"'é\U0001F600'"'"'; echo "${v@E}" | od -c | head -2; printf '"'"'%b\n'"'"' '"'"'é'"'"' | od -c | head -1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for l in C C.UTF-8 xx_YY.UTF-8 POSIX; do LC_ALL=$l; v=$'"'"'\xc3\xa9Z'"'"'; printf "%s %s <%s>\n" $l "${#v}" "${v:1}"; done 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo $(( 64#zz )) $(( 2#101 )); echo $(( 65#1 )) 2>&1; echo $(( 1#1 )) 2>&1; echo $(( 10#1#1 )) 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo $(( 2 ** )) 2>&1; echo $(( 2 ** -1 )) 2>&1; echo $(( 3 ** 4 ** 0 ))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; declare -n r=missing; echo $r 2>&1; echo $(( r + 1 )) 2>&1; a=(1); declare -n e='"'"'a[5]'"'"'; echo $e 2>&1; true
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([a]=1 [林]=1 [é]=1 [x]=1 [ü]=1 [zz]=1 [日本]=1 [b]=1); printf "<%s>" "${!a[@]}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias é=x ü=y a=z B=w ab=1 aB=2 a_=3; alias; alias -p | head -2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=:; set -- a b; cat <<E
$(printf "<%s>" "$*") "$*" $* ${ printf "<%s>" "$*"; }
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'printf "<%s>\n" "$BASH_COMMAND"'"'"' DEBUG
cat <<E >/dev/null; : <<-F
$HOME
E
	x
F
: <<<s
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ if read x <<E
ok
E
then echo "$x"; fi; while read y <<W
w
W
do echo $y; break; done; : <<E"O"F
x
EOF
: <<E && echo ok
x
E
cat <<A && cat <<B || echo no
a
A
b
B
}
declare -f f; eval "$(declare -f f)" && f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ : <<\EOF
x
EOF
: <<'"'"'E F'"'"'
x
E F
}
declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -u extglob; { cat <<E
$(echo @(x))
E
} 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset u; cat <<E
${u:-a"b}c"d} ${u:-"x}y"} ${u:-"}"} ${u:-'"'"'q'"'"'}
$(printf %s "${u:-$'"'"'x\x41'"'"'}")
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset u; HOME=/h; cat <<<${u:-a:~}; cat <<<a:~; cat <<<~; cat <<<"a:~"; set -o posix; cat <<<${u:-a:~}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset IFS; sep=:; declare -n IFS=sep; a=(x y); set -- p q; echo "${a[*]}" "$*"; cat <<<${a[*]}; x="a:b c"; printf "<%s>" $x; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset a b; exec {a}<<<one {b}<<<"${a:+ready}"; cat <&"$b"; exec {c}>/dev/null {d}<<<"${c:-unset}"; cat <&$d | tr -d 0-9
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cat <<E
$(echo "$LINENO"
echo "$LINENO") $LINENO
$(echo "$LINENO")
E
echo $LINENO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval $'"'"'cat <<-"\tX"\nok\n\tX\necho end'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
