# a readonly variable refuses any attribute that
# shapes its value and a list before its elements expand; export's list is made as the words expand, and one for a
# readonly variable ends the line; a compound subscript with blanks may hold expansions and quotes, and one with no =
# after it is a word of its own
"$BASH" -c 'readonly s=t; declare +i s; echo $?; declare +u s; echo $?; declare -c s; echo $?; declare -n s; echo $?; declare -x s; echo $?; declare +n s; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -ri n=1; declare +i n; echo $?; declare -i n; echo $?; readonly -a a=(1); declare +a a; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly a=(old); a=($(echo ran >&2)); echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly a=(old); declare -n r=a; r+=($(echo ran >&2)); echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly x=old; export x=(new); echo reached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly x=old; export x=new y=2; echo $? $y reached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=(one two) y=${#x[@]}; echo "$y"; declare -p x; f(){ export z=(1 2 3) w=${#z[@]}; echo $w; }; f; export -n v=(a) u=${#v[@]}; declare -p v u
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; export x=(a b) y=1; set +x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=1; a=([$i + 1]=v [ $i ]+=w); declare -p a; k=a; declare -A h=(["a b"]=1 [$k x]=2 ["$k y"]=3 [$k]=4 [x$k]=5 [$(echo c d)]=6); declare -p h
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=Q; a=( [a b] [$x y]c [a "$x" b]c$x d ); declare -p a; declare -A h=( [a b] 1 ); declare -p h
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ a=([$i + 1]=v [a b] ["x y"$k]+=2); }; declare -f f; set -x; i=1; a=([$i + 1]=v [a b]); set +x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
