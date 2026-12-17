# the history file of an interactive shell without a terminal (-i on a pipe, also --noediting): ~/.bash_history unless
# HISTFILE is set, appended to what is there; HISTFILE empty: none; -c: none written. HOME is a scratch directory
d=${TMPDIR:-/tmp}/dsh-case-histdflt.$$; mkdir -p $d/h; cd $d
export HOME=$d/h; unset HISTFILE ENV PROMPT_COMMAND
f() { "$BASH" "$@" 2>/dev/null | sed "s|$d|D|g"; }
printf '%s\n' 'echo $HISTFILE' 'echo one' | f --norc -i; cat h/.bash_history
# a new history file is the user's alone (0600), whatever the umask lets through
stat -c %a h/.bash_history
printf '%s\n' 'echo two' | f --norc --noediting -i; cat h/.bash_history
f --norc -i -c 'echo three'; cat h/.bash_history
rm h/.bash_history; printf '%s\n' 'echo four' | HISTFILE= f --norc -i; ls h
rm -rf "$d"
