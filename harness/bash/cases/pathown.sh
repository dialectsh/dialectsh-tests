# A program earlier on PATH than the system's copy runs, not the shell's own utility (spec/01, "Finding a shipped
# utility on PATH"): plain, through env, timeout, xargs, nice, nohup, find -exec, command and exec. Builtins proper
# stay builtins; enable -n sends one to PATH. A name found stays found (the hash table) until PATH changes or hash -r.
mkdir -p fake d
for n in sed grep make echo printf; do printf '#!/bin/sh\necho "fake-%s $*"\n' $n > fake/$n; chmod +x fake/$n; done
PATH=$PWD/fake:/usr/bin:/bin
echo a | sed s/a/ours/
echo a | env sed s/a/ours/
echo a | env LC_ALL=C sed s/a/ours/
echo a | timeout 5 sed s/a/ours/
echo a | timeout 5 env V=1 grep a
echo a | xargs sed s/a/ours/
echo a | nice sed s/a/ours/
echo a | nohup sed s/a/ours/ 2>/dev/null
find fake -name sed -exec sed s/a/ours/ {} \;
echo a | command sed s/a/ours/
(echo a | exec sed s/a/ours/)
make -v
echo b; printf 'c\n'; test 1 && echo t; command echo ce
enable -n echo; echo off; enable echo; echo on
type -t sed grep echo
command -v sed
# the system's copies again: the shell's own utilities stand in
PATH=/usr/bin:/bin
echo a | sed s/a/sys/
echo a | env sed s/a/sys/
echo a | timeout 5 sed s/a/sys/
# found once, kept: a program put earlier on the same PATH later is not seen until hash -r
cp fake/grep d/sed; PATH=$PWD/d2:/usr/bin:/bin
sed s/a/first/ <<< a
mkdir d2; cp fake/grep d2/sed
sed s/a/second/ <<< a
echo a | sed s/a/pipe/
hash -r
sed s/a/third/ <<< a
# command -p: the standard PATH's file replaces what was hashed; a call ours lacks goes to the system's grep
PATH=$PWD/fake:/usr/bin:/bin
sed s/a/x/ <<< a; command -p sed s/a/std/ <<< a; sed s/a/after/ <<< a
command -p grep 'a\|b' <<< a; echo "grep: $?"
# a utility that starts a command looks on its own PATH, never in the shell's hash table; exec uses the table
PATH=/usr/bin:/bin; hash -p /bin/false sed
env sed s/a/env/ <<< a; echo "env: $?"
timeout 5 sed s/a/timeout/ <<< a; echo "timeout: $?"
nice sed s/a/nice/ <<< a; echo "nice: $?"
(exec sed s/a/exec/ <<< a); echo "exec: $?"
hash -r
# a name shared with a builtin: env and exec run the file first on PATH; command and plain calls the builtin
PATH=$PWD/fake:/usr/bin:/bin
env printf hello; (exec printf hello); command printf '%s\n' builtin
# a bash of another place first on PATH runs as itself
mkdir pb; printf '#!/bin/sh\necho "private-bash $*"\n' > pb/bash; chmod +x pb/bash
(PATH=$PWD/pb:/usr/bin:/bin; bash --version; bash -c 'echo x'; env bash -c 'echo y')
# a file of that name that is not executable: permission denied, 126
mkdir ne; printf 'x\n' > ne/sort
(PATH=$PWD/ne; sort </dev/null; echo "sort: $?")
# checkhash: a hashed file gone is searched for again
shopt -s checkhash; mkdir t2; printf '#!/bin/sh\necho t2-sed\n' > t2/sed; chmod +x t2/sed
PATH=$PWD/t2:/usr/bin:/bin
sed s/a/b/ <<< a; rm t2/sed; sed s/a/again/ <<< a; echo "checkhash: $?"
shopt -u checkhash
PATH=/usr/bin:/bin
rm -rf fake d d2 pb ne t2
