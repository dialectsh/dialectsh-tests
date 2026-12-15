# a function's local reference to its own name,
# local -n x=$1 called with x, is told and stands for the global variable of that name
"$BASH" -c 'x=before; f(){ local -n x=$1; x=after; }; f x 2>/dev/null; echo "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(1 2); f(){ local -n a=$1; a+=(3); echo ${#a[@]} ${a[1]} ${!a[@]}; }; f a 2>/dev/null; declare -p a; f(){ local -n v=$1; v=(p q); }; f v 2>/dev/null; declare -p v
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local -n r=$1; r=set; }; f r 2>/dev/null; echo "${r-unset}"; g(){ local -n x=$1; x+=g; }; h(){ local -n x=$1; g x; x+=h; }; x=o; h x 2>/dev/null; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=o; f(){ local x=L; g; echo $x; }; g(){ local -n x=x; x=G; }; f 2>/dev/null; echo $x; f 2>/dev/null; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=1; f(){ local -n x=x; echo $x; x=2; }; f 2>/dev/null; echo $x; f(){ local x=7; local -n x=x; echo $x; x=8; local -n x=x; x+=9; }; f 2>/dev/null; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=1; f(){ local -n x=x; unset x; }; f 2>/dev/null; echo ${x-unset}; f(){ local -n x=x; unset -n x; echo ${x-u}; }; f 2>/dev/null; echo ${x-unset}; f(){ local -n x=x; (x=5; echo $x); echo $x; }; f 2>/dev/null; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=1; f(){ local -n x=x; declare -p | grep -ac up; set | grep -ac up; compgen -v | grep -ac up; declare -x | grep -ac up; env | grep "^x="; x=2; }; f 2>/dev/null; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
