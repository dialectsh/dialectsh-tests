# getopts unsets OPTARG as unset does (a
# caller's local taken away, a name reference itself), a flag's OPTARG made under set -a is exported, a bad name's
# parse leaves the script's variables alone; break in a mapfile callback jumps once mapfile is done; a -u fd is told
# as a number
"$BASH" -c 'OPTARG=outer; finish() { getopts a opt; }; parse() { local OPTARG=inner; finish; printf '"'"'%s\n'"'"' "${OPTARG-unset}"; }; parse
f(){ local OPTARG=v; getopts a o; declare -p OPTARG; }; f
declare -n OPTARG=t; t=old; getopts a o; echo ${t-unset}; declare -p OPTARG
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -a; getopts a o -a; declare -p OPTARG; getopts b: o -b x; declare -p OPTARG
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly _dsh_getopts_; getopts a '"'"'bad-'"'"' -a; echo $? $OPTIND
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in 1 2; do mapfile -tc1 -C "break; #" a <<< $'"'"'one\ntwo'"'"'; printf "st=%s\n" "$?"; done; declare -p a
n=0; for i in 1 2; do mapfile -tc1 -C "n=\$((n+1)); continue; #" a <<< $'"'"'one\ntwo'"'"'; echo in; done; declare -p a; echo $n
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readarray -u +9 a; echo $?; readarray -u 09 a; read -u " 9" a; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
