# an interactive shell (-i) reading -c, eval or a sourced file: a fatal expansion error ends the line it is in
# (status 1) and the next line runs; messages name the shell. A syntax error in -c ends it, told without a place
d=${TMPDIR:-/tmp}/dsh-case-ic.$$; mkdir -p $d
printf 'echo ${x?}; echo s\necho s2\necho (\n' > $d/src.sh
run() { "$BASH" --norc -i -c "$1" </dev/null 2>&1 | grep -v 'terminal process group\|no job control' | sed "s|^${BASH##*/}:|SH:|;s|$d|D|g"; echo "rc=${PIPESTATUS[0]}"; }
run $'set -u; echo $x; echo same\necho next'
run $'f() { echo ${x:?in f}; echo inf; }; f; echo same\necho next'
run $'if :; then\necho ${x:?a}\necho in\nfi\necho next'
run $'echo ${x?}\necho $?'
run $'echo a\nfi\necho b'
run 'eval "echo \${x?}; echo s"; echo st=$?'
run 'eval "echo ("; echo st=$?'
run ". $d/src.sh; echo st=\$?"
run "f() { . $d/src.sh; echo inf; }; f; echo st=\$?"
rm -rf $d
