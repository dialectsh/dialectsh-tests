# assignments before special builtins: for the command only, exported (bash outside posix mode); kept and exported
# in posix mode. Before a readonly variable: reported and dropped, the command runs (posix mode: the shell exits).
# exec passes the inherited _ only while no command has completed
x=1 exec 3>&1; echo "[$x]"; env | grep ^x=
x=1 eval 'echo $x'; echo "[$x]"
x=1 :; echo "[$x]"
(x=1 exec env) | grep ^x=
(unset x; x=1 exec /usr/bin/printenv x)
f() { x=1 exec env | grep ^x=; }; f
readonly r=1
r=2 echo hi; echo "st=$? r=$r"
r=2 env | grep ^r=
f() { echo f; }; r=2 f
(set -o posix; x=1 eval :; echo "[$x]"; env | grep ^x=; x2=1 export y=2; echo "[$x2]"; x3=1 shift 0; echo "[$x3]")
(set -o posix; r=2 /bin/true; echo not here); echo "st=$?"
env -i _=/in/herited PATH=/usr/bin:/bin "$BASH" -c 'exec env' | grep ^_=
env -i _=/in/herited PATH=/usr/bin:/bin "$BASH" -c ':; exec env' | grep -c ^_=
env -i _=/in/herited PATH=/usr/bin:/bin "$BASH" -c 'exec -c env' | grep -c ^_=
