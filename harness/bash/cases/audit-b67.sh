# an invalid number's prefix is
# formatted as a long double too; posix mode reads a float as a double, a range error told; printf -v, read and
# declare tell a bad element subscript as written and leave no variable behind; declare name[sub]=v makes an array
"$BASH" -c 'printf '"'"'%.2f|%g|%g\n'"'"' 0.045kg 1e400kg -0.0x; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; printf '"'"'%.2f|%g|%g|%e\n'"'"' 0.045 1e-400 -1e400 0.045kg; echo "rc=$?"; printf '"'"'%g|%g|%g|%g|%g\n'"'"' 1e-310 0x1p-1080 2.2250738585072014e-308 0 inf; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=-1; printf -v "a[i]" x; echo $?; declare -p a; read "a[i]" <<<x; echo $?; declare -p a; ((a[i]=3)); echo $?; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'b=(1); i=-3; printf -v "b[i]" x; echo $?; declare -p b; c=x; i=-2; printf -v "c[i]" y; echo $?; declare -p c; i=-1; printf -v "c[i]" y; declare -p c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=-1; declare "a[i]=x"; declare -p a; b=x; i=-2; declare "b[i]=y"; declare -p b; f(){ local "d[-1]=x"; declare -p d; }; f; g(){ declare -g "e[-1]=x"; }; g; declare -p e
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare "a[2]=x"; declare -p a; b=x; declare "b[1]=y"; declare -p b; declare -i n=3; declare "n[1]=2+2"; declare -p n
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
