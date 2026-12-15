# bash -i without a terminal: prompts on stderr (the line echoed after them unless --noediting), errors end the
# command not the shell, "exit" at the end; a history list for history and fc
d=${TMPDIR:-/tmp}/dsh-case-inter.$$; mkdir -p $d/h; cd $d
export HOME=$d/h HISTFILE=/dev/null; unset ENV PROMPT_COMMAND
f() { "$BASH" "$@" 2>&1 | grep -v 'job control\|terminal process\|tcsetattr'; }
printf '%s\n' 'echo a \' 'b' ')' 'set -u; echo $nope; echo after' ':|:; shift x' 'echo $?' \
  'g() { local q=1; echo $nope2; }; g; echo "[$q]"' 'cat <<E' 'hd' 'E' 'alias ll="echo LL"' 'll' 'PS1="<\!:\#>\$ "' 'echo y' 'exit 4' |
  PS1='P1$ ' PS2='P2> ' f --norc -i; echo "rc=$?"
printf '%s\n' 'echo ${-//H} "$PS1|$PS2"' 'f() { exit 3; }; f' | f --norc --noediting -i; echo "rc=$?"
# history and fc
printf '%s\n' 'echo one' 'echo a \' 'b' 'for i in 1; do' 'echo $i' 'done' history 'fc -l' 'fc -l -2' 'fc -ln 2 3' \
  'fc -s one=ONE 1' 'echo $HISTCMD' 'fc -e true -1' ')' 'fc -e true' 'history 3' 'echo one' 'echo one' 'history -s added entry' \
  'history 4' 'history -d 1' 'history 2' 'fc -l 1 2' 'echo aa aa' 'fc -s a=b' 'fc -e false' 'echo $?' 'history -d 99' \
  'cat <<E' 'hd' 'E' 'history 2' | PS1='$ ' f --norc --noediting -i
# startup files: ~/.bashrc (not with --norc), --rcfile, $ENV in posix mode; PROMPT_COMMAND keeps $?; -i -c
echo 'X=fromrc' > h/.bashrc; echo 'X=fromrcfile' > rcf; echo 'X=fromenv' > envf
echo 'echo "[$X]"' | PS1= f --noediting -i; echo 'echo "[$X]"' | PS1= f --norc --noediting -i
echo 'echo "[$X]"' | PS1= f --rcfile rcf --noediting -i; echo 'echo "[$X]"' | PS1= ENV='$PWD/envf' f --posix --noediting -i
printf '%s\n' false 'echo a' 'PROMPT_COMMAND=(x y); x() { echo X; }; y() { echo Y; }' 'echo $?' | PS1='$ ' PROMPT_COMMAND='echo PC $?' f --norc --noediting -i
f --norc -i -c 'case $- in *i*) echo has i;; esac; exit 5'; echo "rc=$?"
# a TERM that is not trapped is dropped while input is awaited; a command it is sent to still has it
{ echo 'echo $$ > pid'; sleep 0.5; echo 'sh -c "kill -TERM \$\$; echo survived"; echo rc=$?'; } | PS1= f --norc --noediting -i & sleep 0.3; kill -TERM $(cat pid); wait
# posix mode: trap with an action and no condition is a usage error; trap -p lists every condition
"$BASH" --posix -c 'trap 2; echo $?; trap -p | wc -l; trap -p INT; trap -- INT; echo not here' 2>&1
cd /; rm -rf $d
