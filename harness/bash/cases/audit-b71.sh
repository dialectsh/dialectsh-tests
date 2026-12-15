# what printf -v, getopts and let assign to a
# variable given for the command only goes on to the variable itself; an option that takes no argument leaves OPTARG
# declared with no value; an error unsets an exported one too
"$BASH" -c 'set -- -a file; OPTIND=1 getopts a o; echo "$OPTIND $o"; shift "$((OPTIND-1))"; echo "$1"; unset o; o=x getopts a o -a; echo "${o-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=1; x=tmp let x=5; echo $x; x=1; x=tmp let y=x+1; echo $x $y; declare -i i=1; i=tmp printf -v i 2+2; declare -p i; unset u; u=tmp printf -v u new; declare -p u
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=1; x=tmp printf -v x new; x=tmp2 printf -v x %s "$x"; echo $x; f(){ local x=1; x=tmp printf -v x new; echo $x; }; f; x=1; x=tmp read x <<<n; echo $x; x=tmp builtin printf -v x b; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=1; export x; x=tmp printf -v x new; declare -p x; x=tmp eval x=e; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'getopts a o -a; declare -p OPTARG; OPTARG=x; getopts a o -a; declare -p OPTARG; echo "${OPTARG-unset}"; getopts a o -z 2>/dev/null; declare -p OPTARG
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export OPTARG=1; getopts a o -a; declare -p OPTARG; OPTIND=1; getopts a: o -a 2>/dev/null; OPTARG=new; /usr/bin/printenv OPTARG; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local OPTARG=1; getopts a o -a; declare -p OPTARG; }; f; declare -p OPTARG; declare -i OPTARG=3; OPTIND=1; getopts a o -a; declare -p OPTARG
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
