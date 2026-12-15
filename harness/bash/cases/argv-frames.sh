# BASH_ARGV/BASH_ARGC: a sourced file given nothing pushes its name; under extdebug functions and sourced files push their arguments
d=$(mktemp -d); cd "$d"
printf 'echo "S ${#BASH_ARGV[@]}:${BASH_ARGV[*]} | ${BASH_ARGC[*]}"\n' > a1.sh
T='p() { echo "$1 ${#BASH_ARGV[@]}:${BASH_ARGV[*]} | ${BASH_ARGC[*]}"; }; echo "T ${BASH_ARGV[*]}"; p top; f() { p f; }; f a b; . ./a1.sh; . ./a1.sh k l; g() { . ./a1.sh; . ./a1.sh m; }; g c; f'
"$BASH" -c "$T" x0 x1 x2; "$BASH" -c "shopt -s extdebug; $T" x0 x1 x2
T2='p() { echo "$1 ${#BASH_ARGV[@]}:${BASH_ARGV[*]} | ${BASH_ARGC[*]}"; }; f() { p f; }; f a; . ./a1.sh; . ./a1.sh k l; f'
echo "$T2" | "$BASH"
# the call stack's arrays: not unset, assignments lost, no local
for t in 'unset BASH_SOURCE; echo $?; unset "BASH_ARGV[0]"; echo $?; unset FUNCNAME; echo $?' 'BASH_SOURCE=x; echo "[$BASH_SOURCE]"; GROUPS=5; echo "${GROUPS:+set}"; FUNCNAME=x; echo "[$FUNCNAME]"' \
  'f(){ local FUNCNAME=z; echo $?; local GROUPS; echo $?; local DIRSTACK; echo $?; }; f' 'unset FUNCNAME; FUNCNAME=x; echo "[$FUNCNAME]"'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; done
# $_ before any command: the name the shell was started by
env -i PATH=/usr/bin:/bin "$BASH" -c 'echo "[${_##*/}]"'
cd /; rm -rf "$d"
