# coproc: a job whose output and input are pipes to the shell; process substitutions are processes that can be
# waited for and that outlive the command
coproc cat
echo "fds ${COPROC[@]}"
echo hi >&"${COPROC[1]}"; read -r -u "${COPROC[0]}" l; echo "got $l"
jobs
exec {COPROC[1]}>&-
wait "$COPROC_PID"; echo "st=$? [${COPROC[*]}] [${COPROC_PID-unset}]"
coproc UP { tr a-z A-Z; }
echo abc >&"${UP[1]}"; exec {w}>&"${UP[1]}"-; exec {w}>&-
read -r -u "${UP[0]}" x; echo "$x"
wait $!; echo "st=$?"
coproc { exit 3; }; wait $!; echo "st=$?"
coproc { sleep 0.1; }; sleep 0.4; echo "[${COPROC_PID-unset}]"
( coproc Q { :; }; wait; echo "sub ${#Q[@]}" )
# More than a pipeful, so the reader must drain the producer before wait.
coproc { seq 100000; }; p=$COPROC_PID
n=$(wc -l <&"${COPROC[0]}"); echo "count=$n"; wait "$p"; echo "producer=$?"
coproc P { read -r line; echo "$line"; }; p=$P_PID
reply=$(echo request >&"${P[1]}"; /usr/bin/cat <&"${P[0]}")
echo "reply=$reply"; wait "$p"
cat <(echo a) <(echo b)
diff <(printf 'a\nb\n') <(printf 'a\nc\n'); echo "diff=$?"
: <(exit 4); wait $!; echo "psub=$?"; wait $!; echo "again=$?"
: >(sleep 0.2; echo late); wait; echo after
echo out > >(sed 's/^/> /'); wait $!
( wait $!; echo "child=$?" ) 2>/dev/null
exec 3< <(echo fd3); cat <&3; exec 3<&-
y=5; exec 5>/dev/null; exec 6>&$y-; [ -e /dev/fd/5 ] || echo moved; exec 6>&-
