# set -n, set +B, set -u with ${#a[i]} and x+=,
# getopts within a word after OPTIND or set --, leaving posix mode, local - and inherit_errexit, cd (-L falling
# back, cdable_vars, //, CDPATH), source (nested arguments, -p, directories, binary text and NUL bytes, caller,
# RETURN traps, bash_source_fullpath), LINENO in loops and RETURN traps, BASH_ALIASES, local BASH_ARGV0, aliases
# (reserved words, after f(), a blank-ended alias before quoted words, before a redirection), type -f, umask,
# an arithmetic comma list cut short, empty associative keys through printf -v and read
"$BASH" -c 'v='"'"'one two'"'"'; set -x; declare -A a=(k $v); set +x; printf '"'"'<%s>\n'"'"' "${a[k]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set +B; export x={one,two}; echo "$x"; set -B; export y={a,b}; echo "$y"; declare -p y
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -n; echo ran
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ set -n; echo infn; }; f; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o noexec; echo n2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; x+=a; echo $x; y+=b env | grep ^y=; a=([5]=x); echo "${#a[1]}"; echo "${#a[@]}"; declare -A h=([a]=1); echo ${#h[b]}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; s=x; echo ${#s[1]}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; x=$(< /dev/null) y=$?; echo "$y"; set -o posix; false; x=$(< /dev/null) y=$?; echo "$y"; false; x=$(true) y=$?; echo $y; false; x=$(< /nonexist) y=$?; echo $y
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- -ab; getopts abc x; set -- -c; getopts abc x; echo "<$x>"; set -- -xy -z; while getopts xyz o; do echo -n $o; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s inherit_errexit; set -o posix; set +o posix; shopt -p inherit_errexit; set -o posix; shopt -u inherit_errexit; set +o posix; shopt -p inherit_errexit shift_verbose; shopt -s expand_aliases; set +o posix; shopt -p expand_aliases
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local -; shopt -s inherit_errexit nullglob; }; f; shopt -p inherit_errexit nullglob; g(){ local -; set -o posix; shopt -p inherit_errexit; }; g; shopt -p inherit_errexit; echo ${POSIXLY_CORRECT-unset}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd -L /bin/../share && echo "$PWD $(pwd)"; shopt -s cdable_vars; dest=/usr; cd dest; echo "rc=$? $PWD"; cd /; cd dest/; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; cd usr; pwd; cd //; pwd; cd //usr; cd ..; pwd; cd usr; pwd; cd //; cd ..; pwd; cd /tmp; cd ..; pwd
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([@]=1 [a@b]=2); declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a2=(); echo "[${a2[-1]}]"; unset c; echo "[${c[-1]}]"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PATH=/nonexistent; bash -c '"'"'exit 42'"'"'; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval $'"'"'set -n\n:'"'"'; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'set -- new\n'"'"' > n1.sh; printf '"'"'. ./n1.sh nestarg; echo "in1:$1"\n'"'"' > i1.sh; printf '"'"'. ./n1.sh; echo "in2:$1"\n'"'"' > i2.sh
set -- outer; . ./i1.sh inner; echo "o1:$1"; set -- outer; . ./i2.sh inner; echo "o2:$1"; f(){ . ./n1.sh a; echo "f:$1"; }; f fa; echo "o5:$1"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo '"'"'echo got'"'"' > srcme.sh; set -o posix; shopt -u sourcepath; . srcme.sh; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias a1=x; BASH_ALIASES=([b]=y); alias; BASH_ALIASES+=([c]=z); alias c; unset BASH_ALIASES; BASH_ALIASES=([d]=w); alias d; declare -p BASH_ALIASES
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'g(){ trap "trap - RETURN; return 42" RETURN; . /dev/null; echo continued; }; g; echo rc=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'echo a\0\0b\necho c\n'"'"' > z1.sh; . ./z1.sh; printf '"'"'echo a\0b\0c\necho d\n'"'"' > z2.sh; . ./z2.sh; { printf '"'"'#'"'"'; head -c 1024 /dev/zero; printf '"'"'\necho c\n'"'"'; } > z3.sh; . ./z3.sh; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo "D$LINENO"'"'"' DEBUG
for i in a b; do
  :
done
for ((j=0;j<2;j++)); do
  :
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo "R$LINENO"'"'"' RETURN
set -T
f(){
  :
  :
}
f
g()
{
  return 3
}
g
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; command . /dev/stdin <<< '"'"')'"'"' 2>/dev/null; echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'\xef\xbb\xbfecho yes\n'"'"' > bom.sh; . ./bom.sh; echo rc=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias p="echo " w=ok
p "a" w
p $HOME w
p a\b w
p 2>/dev/null w
p "a" b w
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias p="echo 2" r="echo x"
p>&2
r>/dev/null; r<"/dev/null"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias if="echo IF" "{"="echo B" fi="echo F"
if a
{ c
echo q; fi
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias begin="{" end="}"
f() begin echo ok; end
function g begin echo g; end
f; g
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- -a -bcd -e; getopts abcde o; getopts abcde o; OPTIND=3; getopts abcde o; echo -n "$o $OPTIND / "; getopts abcde o; echo "$o $OPTIND"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'getopts ":?" opt "-?"; echo "$opt ${OPTARG-unset} $?"; getopts "?" o2 "-?"; echo "$o2 ${OPTARG-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias a=:; type -f a; type -tf a; type -aft a; alias ls=x; type -af ls | head -1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /tmp; CDPATH=/; cd usr; echo "$PWD"; cd /bin; set -o posix; pwd -P; echo "$PWD"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'let "x=1, +"; echo "$? ${x-unset}"; ((a=1, b=2 +)); echo "${a-u} ${b-u}"; ((d=1?2,3:4, +)); echo "${d-u}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'umask 022; umask 2000000000000000000000; echo "$? $(umask)"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; unset PWD; cd /usr; echo "${OLDPWD-unset} $PWD"; PWD=/fake; cd /bin; echo "$OLDPWD"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; key=; printf -v '"'"'a[$key]'"'"' %s new; echo "$? ${#a[@]}"; read '"'"'a[$key]'"'"' <<< r; echo "$? ${#a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mkdir -p dir; set -o posix; . ./dir/; echo status=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(keep); wait -n -p "a[0]"; echo "$? ${a[0]-gone}"; b=x; wait -n -p b; echo "$? ${b-gone}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'n=1; f(){ local n=9; declare -gi n=n+1; }; f; echo "$n"; x=G; declare -n r=x; g(){ local x=L; declare -g r=V; echo "in:$x"; }; g; echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd -n /usr >/dev/null; DIRSTACK[1]=/tmp; dirs; DIRSTACK[0]=/var; DIRSTACK[5]=/x; dirs
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$'"'"'\302\205'"'"'; declare -p x; printf '"'"'%s\n'"'"' "${x@Q}"; printf '"'"'%q\n'"'"' $'"'"'\303\251\377'"'"' café
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; : café; PS4='"'"'é '"'"'; eval :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v='"'"'one two'"'"'; set -x; declare -A a=(k $v); set +x; printf '"'"'<%s>\n'"'"' "${a[k]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; : café
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$'"'"'\302\205'"'"'; declare -p x; printf '"'"'%s\n'"'"' "${x@Q}"; printf '"'"'%q\n'"'"' $'"'"'\303\251\377'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS4='"'"'é '"'"'; set -x; eval :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; a=([5]=x); echo "${#a[1]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -n; echo ran
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; x+=one printenv x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local -; set -o posix; }; f; shopt -p inherit_errexit; echo "${POSIXLY_CORRECT-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- -ab; getopts abc x; set -- -c; getopts abc x; echo "<$x>"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set +B; export x={one,two}; echo "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; false; x=$(< /dev/null) y=$?; echo "$y"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; set +o posix; shopt -p expand_aliases
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; shopt -s cdable_vars; dest=/usr; cd dest 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd -L /bin/../share && pwd
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; key=; printf -v '"'"'a[$key]'"'"' %s new 2>/dev/null; echo "$? ${#a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd -n /usr >/dev/null; DIRSTACK[1]=/tmp; popd >/dev/null; pwd
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'n=1; f(){ local n=9; declare -gi n=n+1; }; f; echo "$n"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s cdable_vars; dest=/usr; cd dest
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; unset PWD; cd /usr; echo "${OLDPWD-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- -a -bc; getopts abc o; getopts abc o; OPTIND=2; getopts abc o; echo "$o $OPTIND"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.utf8; printf -v x '"'"'%.1ls'"'"' é; [[ $x == é ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(keep); wait -n -p '"'"'a[0]'"'"'; echo "$? ${a[0]-gone}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /tmp; CDPATH=/:/proc/self; cd root
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -u shift_verbose; f(){ local -; set -o posix; }; f; shopt -q shift_verbose
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'let '"'"'x=1, +'"'"' 2>/dev/null; echo "$? ${x-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /bin; set -o posix; pwd -P >/dev/null; echo "$PWD"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=G; declare -n r=x; f(){ local x=L; declare -g r=V; }; f; echo "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias a=:; type -aft a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd //; pwd
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'getopts '"'"':?'"'"' opt '"'"'-?'"'"'; echo "$opt ${OPTARG-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'umask 022; umask 2000000000000000000000 2>/dev/null; echo "$? $(umask)"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- outer
. /dev/stdin inner <<< '"'"'. /dev/stdin nested <<< "set -- new"'"'"'
echo "$1"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev/stdin <<< '"'"'eval ")"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; shopt -s bash_source_fullpath; set -T
trap '"'"'if [[ $BASH_SOURCE ]]; then echo "${BASH_SOURCE:0:1}"; return; fi'"'"' DEBUG
. ./etc/os-release
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'echo init\n'"'"' | BASH_ENV=/dev/stdin /usr/bin/bash -c '"'"'echo main'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev/stdin <<< $'"'"'\xef\xbb\xbfecho yes'"'"' 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases
alias p='"'"'echo '"'"' w=ok
p '"'"'arg'"'"' w
p </dev/null w
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo "$LINENO"'"'"' DEBUG
for i in a b; do
  :
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap '"'"'trap - RETURN; return 42'"'"' RETURN; . /dev/null; echo continued; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev/stdin <<< '"'"'. /dev/stdin <<< "caller 0"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASH_ALIASES=([hi]='"'"'echo yes'"'"')
alias hi
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev/null/child
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix
command . /dev/stdin <<< '"'"')'"'"' 2>/dev/null
echo "rc=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev/stdin < <(printf '"'"'#'"'"'; head -c 1024 /dev/zero; printf '"'"'\necho parsed\n'"'"')
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases
alias p='"'"'echo 2'"'"'
p>&2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -T
trap '"'"'echo "$LINENO"'"'"' RETURN
f(){
  :
}
f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases
alias if='"'"'echo IF'"'"'
if arg
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. -p /dev null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; shopt -u sourcepath; cd /dev; . stdin <<< '"'"'echo reached'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases
alias begin='"'"'{'"'"'
f() begin echo ok; }
f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval $'"'"'set -n\n:'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
