# redirections and test: >&N- moves N (and puts it back after a compound command), command -- exec
# keeps its redirections, a failed exec redirection undoes the earlier ones, {var} descriptors made in their turn,
# compound redirections expand with LINENO where the command ends, here-string ~ after :, test's grouping and
# messages, a bad regular expression in [[ ]] is false there, BASH_REMATCH readonly or associative
T=$(mktemp -d) || exit 1; trap 'rm -rf "$T"' EXIT; cd "$T" || exit 1
"$BASH" -c 'exec 3>&1
exec >&3-
echo restored
echo gone >&3
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1; { echo D; } >&3-
echo after >&3
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command -- exec 3>&1; echo p >&3
command -p exec 4>&1; echo q >&4
command -v exec 5>&1; echo r >&5
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f() { cat
} <<< $LINENO
f
for i in 1; do
cat; done <<< $LINENO
case x in x) cat;;
esac <<< $LINENO
{ cat
} <<< "$LINENO"
(cat
) <<< $LINENO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/demo
cat <<< ~; cat <<< a:~; cat <<< a=~; cat <<< "a:~"; cat <<< x~; cat <<< a:~/b:~; x=a; cat <<< $x:~; cat <<< a:\~
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ :; } >/dev/null {g}>&1; echo vis >&$g
{ :; } {h}>&1 >/dev/null; echo vis2 >&$h
: >/dev/null {i}>&1; echo vis3 >&$i
{ :; } &>/dev/null {fd}>&2; echo hidden >&"$fd"; echo visible
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1 2>/dev/null </dev/null/missing
echo "exec=$?"
: 2>/dev/null >&3
echo "fd=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for t in "test a -n b c" "test a = b = c d" "test -n a -z" "test x -a y z w" "test x -a y -a" "test x '"'"'('"'"' y" "test x '"'"')'"'"' y z" "test '"'"'('"'"' '"'"'('"'"' x '"'"')'"'"' '"'"')'"'"'" "test x -a '"'"'('"'"' y -o '"'"'('"'"' z '"'"')'"'"' '"'"')'"'"'" "test '"'"'('"'"' x -a '"'"'('"'"' x '"'"')'"'"' '"'"')'"'"'" "[ -n foo -n bar ]"; do eval "$t"; echo "$t: $?"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 're='"'"'['"'"'
[[ x =~ $re || -n x ]]; echo $?
[[ x =~ $re ]]; echo $?
[[ x =~ $re && -n x ]]; echo $?
[[ ! x =~ $re ]]; echo $?
[[ x =~ | ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly BASH_REMATCH=old; [[ new =~ (new) ]]; echo $? "${BASH_REMATCH[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A BASH_REMATCH=([o]=x); [[ new =~ (new) ]]; echo $? "${BASH_REMATCH[o]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; [[ /h/x =~ ~/x ]]; echo $?; x=~; [[ a=/h =~ a=~ ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 're='"'"'['"'"'; [[ x =~ $re || -n x ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=$PWD/test-home; [[ path=$HOME =~ path=~ ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A BASH_REMATCH=([old]=x); [[ new =~ (new) ]]; declare -p BASH_REMATCH
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly BASH_REMATCH=old; [[ new =~ (new) ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'test '"'"'('"'"' x -a '"'"'('"'"' x '"'"')'"'"' '"'"')'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[ -n foo -n bar ]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ x =~ | ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1
exec >&3-
echo restored
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3<<< input
while read -r line; do echo "$line"; done 0<&3-
: 2>/dev/null <&3
echo "open=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1 2>/dev/null </dev/null/missing
echo "exec=$?"
: 2>/dev/null >&3
echo "fd=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ :; } &>/dev/null {fd}>&2
echo hidden >&"$fd"
{ :; } &>>/dev/null {fd}>&2
echo hidden >&"$fd"
echo visible
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command -- exec 3>&1
echo persisted >&3
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'while read -r line; do
  printf '"'"'%s\n'"'"' "$line"
done <<< "$LINENO"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/demo
cat <<< prefix:~
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
