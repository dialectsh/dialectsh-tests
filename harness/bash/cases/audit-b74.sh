# a child bash knows its directory by
# the PWD it inherits; read keeps a \r after a delimiter when the last name's rest has more; cd goes by the path as
# written when its logical walk fails; pushd and popd take the last index and go through cd's own checks
"$BASH" -c 'cd /bin; bash -c '"'"'pwd -L; pwd; cd ..; pwd'"'"'; pwd -L; PWD=/nonexist bash -c '"'"'pwd; echo $PWD'"'"'; PWD=/bin/../bin bash -c '"'"'echo $PWD; pwd; cd ..; pwd'"'"'; PWD=rel bash -c '"'"'pwd'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for ifs in $'"'"',\r'"'"' $'"'"', \r'"'"' $'"'"',\r\t'"'"'; do for inp in $'"'"'\rA,\rB,C'"'"' $'"'"'A,\r\rB,C'"'"' $'"'"'A, \rB,C'"'"' $'"'"'A,\r B,C'"'"' $'"'"'\rA,'"'"' $'"'"'\rA,\r'"'"' $'"'"'\rA\r,'"'"' $'"'"'\rA,B'"'"'; do IFS=$ifs read -r x y <<< "$inp"; printf '"'"'%q %q|'"'"' "$x" "$y"; IFS=$ifs read -r x <<< "$inp"; printf '"'"'%q\n'"'"' "$x"; done; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd -L /bin/../share/.. && pwd; cd /nonexist/.. ; echo $?; cd /bin/../share/../bin && pwd && echo $PWD; (set -o posix; cd /bin/../share/..; echo $?)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd -n /usr >/dev/null; pushd -n /tmp >/dev/null; popd +1 -0; pushd -n /usr >/dev/null; popd -0 +1; popd +1 bad; echo $?; popd +1 +5; echo $?; pushd -n /usr >/dev/null; pushd +1 -0; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd -n "" >/dev/null; popd; echo $?; dirs -c; shopt -s cdable_vars; dest=/tmp; pushd dest; cd /tmp; usr=/tmp; CDPATH=/ cd usr; pwd
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
