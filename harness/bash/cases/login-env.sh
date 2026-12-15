# login shells (profile, logout, login_shell), exec -a / -l, and what bash puts in an executed command's
# environment: _ (the command's path) and SHLVL (one lower for a command exec'd in the shell's place)
export HOME=$PWD
printf 'echo profile ran\nPV=1\n' > .bash_profile
printf 'echo logout ran\n' > .bash_logout
printf 'echo dot-profile\n' > .profile
bash --noprofile -l -c 'echo "PV=$PV"; trap "echo exit trap" EXIT; shopt login_shell; (exit 0); echo after'
bash -l -c 'shopt -q login_shell && echo login; exit 3'; echo "st=$?"
printf '%s\n' '#!/bin/bash -l' 'shopt -q login_shell && echo "login PV=$PV $1"' 'exit 5' > check-env
chmod +x check-env
(set -e; ./check-env arg; echo unexpected); echo "st=$?"
printf '%s\n' '#!/bin/bash -Q' 'echo unexpected' > check-env
(set -e; ./check-env 2>/dev/null; echo unexpected); echo "st=$?"
# Only spaces and tabs separate the interpreter from its single argument.
printf '#!/bin/bash\r\necho unexpected >ran\r\n' >check-env
./check-env 2>/dev/null; echo "crlf=$?"
printf '#!/bin/bash \t \necho "plain $1"\n' >check-env
./check-env arg
printf '#!/usr/bin/env bash -e\necho unexpected >ran\n' >check-env
./check-env 2>/dev/null; echo "unsplit=$?"
printf '#!/usr/bin/env -S bash -e\necho "split $1"\n' >check-env
./check-env arg
bash -c 'shopt login_shell'
bash -c 'exec -a myname bash -c "echo \$0"'
bash -c 'exec -l bash -c "shopt -p login_shell; echo \$0"' | grep -v ran
bash -c 'exec -a -x bash --noprofile -c "shopt login_shell"'
rm .bash_profile; bash -l -c 'echo x' 2>&1
# _ in the environment of what runs
env | grep '^_='
X=1 printenv _
f() { printenv _; }; f
xargs printenv _ </dev/null
bash -c 'printenv _'
(printenv _)
printenv _ | cat
env -i env
# SHLVL as bash passes it on
unset SHLVL; export SHLVL=4
bash -c 'printenv SHLVL'
bash -c 'printenv SHLVL; :'
bash -c ': ; printenv SHLVL'
bash -c 'true && printenv SHLVL'
bash -c 'printenv SHLVL | cat'
bash -c '(printenv SHLVL)'
bash -c 'x=$(printenv SHLVL); echo $x'
bash -c 'trap "echo t" EXIT; printenv SHLVL'
bash -c 'f() { printenv SHLVL; }; f'
bash -c 'exec printenv SHLVL'
bash -c 'printenv SHLVL &' | cat
bash -c 'command printenv SHLVL'
bash -c 'bash -c "printenv SHLVL"'
bash -c 'printenv SHLVL
'
bash -c 'printenv SHLVL

'
bash -c 'printenv SHLVL 2>/dev/null'
shopt -s | head -3; shopt globskipdots
