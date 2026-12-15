# set -e: an arithmetic error goes back to the top without ending the script (other expansion errors end it); test: no
# integer past 64 bits; hash -p DIR refused, -l quoted, -r after the checks, a NAME not found loses its entry; alias
# display of ' and -NAME; name=( ) as written for declare -f/BASH_COMMAND, an argument of eval and alias
SH=$BASH
for body in 'x=$((1/0))' 'echo $((1/0))' 'readonly r=1; r=2' 'echo ${x!}' 'x=$(( exit 5 ))' 'a[1/0]=2' 'declare -i i; i=1/0' 'echo ${x:0:1/0}'; do
  printf 'set -e\n%s\necho "next $?"\n' "$body" > ${TMPDIR:-/tmp}/se.$$.sh; "$SH" ${TMPDIR:-/tmp}/se.$$.sh 2>&1 | tail -1 | sed 's,^[^:]*: line,line,'; echo "rc=${PIPESTATUS[0]}"; done
rm ${TMPDIR:-/tmp}/se.$$.sh
[ 99999999999999999999 -ge 1 ]; echo $?; [ -9223372036854775809 -le 1 ]; echo $?; [ 9223372036854775807 -eq 9223372036854775807 ]; echo $?
mkdir -p ${TMPDIR:-/tmp}/hp.$$/adir; cd ${TMPDIR:-/tmp}/hp.$$
hash -p adir bad1 bad2; echo "rc=$?"; hash -t bad1
hash -p "/a b" s1; hash -p "/a'q" s2; hash -p $'/x\ny' s3; hash -p "/a\$b" s4; hash -p "/~x" s5; hash -l; hash -t -l s1 s4
hash -p /bin/true seeded; hash -r -t; hash -t seeded
hash -p /bin/true nope; hash nope; echo $?; hash -t nope
cd /; rm -r ${TMPDIR:-/tmp}/hp.$$
alias a="'" b="''" c="x'" -- -z=y; alias; alias -- -z; set -o posix; alias; alias -p; set +o posix
alias a=(1 2) b=y; echo "rc=$?"; alias b
f() { eval a=(  1   "2" ) b+=( x ); declare c=( 3  # c
  [k]=2   [x y]=3 ); }; declare -f f; f; declare -p a b c
trap 'echo "[$BASH_COMMAND]"' DEBUG; z=(  1   2 ); trap - DEBUG
