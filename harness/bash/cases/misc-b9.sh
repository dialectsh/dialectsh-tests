# set -a: an array element made does not export its array, a variable declare makes is exported; readonly and
# export through a reference to an element; read checks every -u; coproc with a word that is no name; compgen -W
# that does not parse; hash NAME takes executables only; suspend with an operand; fc -l numbers in 32 bits;
# $'...' read from standard input across lines, \x{...} and \cX; {$va,$ba}r; printf's \x without digits
D=${TMPDIR:-/tmp}/mb9.$$; mkdir -p $D/d1; cd $D
printf "\xg|\n" 2>&1; printf "%b|\n" "\xz" 2>&1; echo -e "\xz"
(
set -a
a[1]=x; declare -p a
b=(1); b[2]=y; declare -p b
c=1; c[1]=2; declare -p c
declare -i d; declare -p d
declare d2; declare -p d2
declare -a d3; declare -p d3
B[k]=v; declare -p B
f() { local -i li; declare -p li; declare -n nr=d2; declare -p nr; }; f
export -n d2; declare d2; declare -p d2
)
arr=(a b c); declare -n ref='arr[1]'
readonly ref 2>&1; echo "rc=$?"; export ref=z 2>&1; echo "rc=$?"; declare -p arr
x=keep; read -u 99 -u 0 x <<< data 2>&1; echo "rc=$? x=$x"
coproc 123bad { echo x; } 2>&1
echo "coproc: $?"
w='a $(echo b'; compgen -W "$w" 2>/dev/null; echo "not reached"
echo "after compgen: $?"
touch d1/only; (PATH=d1; hash only 2>&1; echo "hash: $?")
suspend foo 2>&1; echo "not reached"
echo "after suspend: $?"
printf 'echo $'"'"'a\\\nb'"'"' end\necho $'"'"'c\nd'"'"'\n' | $BASH
printf '%s|' $'\x{65}' $'\x{965}' $'\x{65R}' "$($BASH -c "echo \$'a\x{}R'")" $'\c!' $'\c0' $'\c{' $'\c?' | od -An -c
v=1; va=A; vb=B; var=value; bar=other
echo $v{a,b} {$va,$ba}r "{$va,$ba}r" {${va},$ba}r {$va,}r
rm -rf $D
