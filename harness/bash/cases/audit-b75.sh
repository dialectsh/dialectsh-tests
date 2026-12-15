# cd with PWD unset leaves OLDPWD with no
# value; a readonly PWD or OLDPWD fails cd, which has gone there; PWD= and OLDPWD= before cd stay; DIRSTACK
# takes a negative index and ignores a plain assignment
"$BASH" -c 'cd /; unset PWD; cd /usr; declare -p OLDPWD PWD; cd /tmp; /usr/bin/printenv OLDPWD PWD; unset PWD OLDPWD; cd /usr; declare -p OLDPWD
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; PWD=/tmp cd /usr; echo "$PWD $OLDPWD"; OLDPWD=/x cd /; echo "$PWD $OLDPWD"; PWD=/tmp pushd /usr; echo "$PWD $OLDPWD"; X=1 cd /usr; echo ${X-u}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; (readonly OLDPWD; cd /usr; echo $? $PWD; pwd); (readonly PWD; OLDPWD=/tmp; cd -; echo $? $PWD; pwd)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd -n /usr >/dev/null; DIRSTACK[-1]=/bin; dirs -l; DIRSTACK=label; printf "%s\n" "${DIRSTACK[@]}"; DIRSTACK[-2]=/tmp; dirs; DIRSTACK[-5]=/x; echo $?; dirs
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
