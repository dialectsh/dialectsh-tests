# a command's redirections are the child's: the shell's own table is unchanged while it runs
t=$(mktemp -u)
f() { ls -1 /proc/$BASHPID/fd >"$t"; IFS=$'\n' read -d '' -ra o <"$t"; echo "$1: ${o[*]}"; }
( f sub )
( exec 7>/dev/null; f with7 )
# (a program outside sees no /proc entry for a subshell's virtual pid: not compared)
g() { f bg; }; g & wait
rm -f "$t"
