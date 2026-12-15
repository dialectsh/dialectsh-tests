# declare and local on SHELLOPTS and BASHOPTS (dynamic, readonly, -x
# exporting the value); login_shell and restricted_shell not set by shopt; -O assoc_expand_once as
# array_expand_once; s in $- with -c; eval name=( ) taking the elements expanded and joined; set -e not ended by an
# arithmetic error in eval; an unended name=( ) list: status 1; an alias for ! after ;. (condition and lookup
# class:] against multibyte characters, with nocasematch too; PATH given twice before a builtin;
# a name assigned before builtin export or command export staying
"$BASH" -c 'declare -x SHELLOPTS; set -o pipefail; echo "$SHELLOPTS"; printenv SHELLOPTS; declare -p SHELLOPTS
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare SHELLOPTS; echo "$SHELLOPTS"; declare -p SHELLOPTS; declare -r BASHOPTS; echo "${BASHOPTS:0:5}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local SHELLOPTS; }; f; echo $?; g(){ local BASHOPTS=x; echo ${BASHOPTS:0:5}; }; g; echo $?; h(){ declare SHELLOPTS; echo ${SHELLOPTS:0:5}; }; h; echo $?; k(){ declare -g SHELLOPTS; echo ${SHELLOPTS:0:5}; }; k; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s login_shell restricted_shell; echo $?; shopt -p login_shell restricted_shell
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -O assoc_expand_once -c '"'"'shopt -p array_expand_once'"'"'; "$BASH" -O array_expand_once -c '"'"'shopt -p assoc_expand_once'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -cs '"'"'echo "$-"'"'"' </dev/null; "$BASH" -s -c '"'"'echo "$-"'"'"' </dev/null; echo '"'"'echo "$-"'"'"' | "$BASH" -s
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e
eval '"'"': $((1/0))
echo survived'"'"'
echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo a; . /dev/stdin <<<"a=("; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x='"'"'p q'"'"'; eval a=("$x" '"'"'r s'"'"'); echo "${#a[@]}"; eval b=(1 "2 3") c=4; echo "${#b[@]}$c"; eval e=([k]="1 2" z) f+=(1); declare -p e f; eval j=(); declare -p j
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; eval '"'"'a=('"'"' 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -c '"'"'a=(1 2'"'"' 2>/dev/null; echo $?; "$BASH" -c '"'"'echo "'"'"' 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases
alias unless="!"
eval "unless false"; echo $?
eval ":; unless false"; echo $?
:; unless false; echo $?
alias neg="! "
eval ":; neg false"; echo $?
alias x="echo X"
x; ! x; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval '"'"'a=(1 2'"'"' 2>/dev/null; echo $?; eval '"'"'echo $('"'"' 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PATH=/usr/bin:/bin; PATH=/foo PATH=/bar true; echo "$PATH"; PATH=/foo PATH=/bin command true; echo "$PATH"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=ok2 builtin export x; echo $x; y=yes command export y; echo $y; z=1 builtin readonly z; echo $z; w=2 command builtin export w; echo $w; v=3 command -p export v; echo ${v-unset}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; [[ é = ? ]]; echo $?; [[ éA = ??? ]]; echo $?; [[ éA = ?[[:alpha:]] ]]; echo $?; [[ éA = ??[[:alpha:]] ]]; echo $?; [[ é = [![:alpha:]] ]]; echo $?; [[ é = [[:upper:]] ]]; echo $?; [[ É = [[:upper:]] ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; case éA in ??[[:alpha:]]) echo m;; *) echo n;; esac; x=éAé; echo "${x//[[:alpha:]]/.}" "${x//[![:upper:]]/.}" "${x#?}"; [[ 日本 = [[:alpha:]][[:alpha:]] ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; shopt -s nocasematch; [[ É == [[:upper:]] ]]; echo $?; [[ é == [[:upper:]] ]]; echo $?; [[ É == é ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
