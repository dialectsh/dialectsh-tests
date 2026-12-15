# the end of a text: a final backslash stays one; an end inside (( )), $(( )) or a=( ) is told at the line the
# construct starts on; for/select with no name is a syntax error, a word that is no name fails when the loop runs
c() { "$BASH" -c "$1" 2>&1 | sed 's/^[^:]*: -c: /-c: /;s/^[^:]*: line /line /;s/^[^:]*: eval: /eval: /'; echo "rc=${PIPESTATUS[0]}"; }
c 'echo \'; c 'echo a\'; c 'echo \\\'; c 'eval "echo \\"'; c 'eval "echo ("; echo st=$?'
c 'for'; c 'select'; c 'for ;'; c 'for ((' ; c '((1+'; c 'a=(1'; c 'echo $((1+')
c $'echo a\na=(1\n\n'; c $'echo a\n((1+\nb\n\n'; c $'echo a\nx=$((1+\n\n'
c 'for 1x; do echo in; done; echo $?'; c 'select 1x in a; do :; done; echo $?'
c 'for "x" in a; do echo $x; done; echo $?'; c 'for 1x in $(echo hi >&2); do :; done; echo $?'
c 'f() { for 1x in a; do :; done; }; echo def; f; echo $?'; c 'set -o posix; for 1x in a; do :; done; echo $?'
c 'for in in a; do echo $in; done'
