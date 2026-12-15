# set -o history in a script keeps what it reads (no HISTCONTROL there); history's options as getopt reads them;
# HISTTIMEFORMAT and #<seconds> lines; interactive: +o history, HISTIGNORE (&), the fc line kept or not; fc -l ranges
d=$(mktemp -d); cd "$d"; export HISTFILE=$d/hf
run() { rm -f "$HISTFILE"; printf '%s\n' "$@" > s.sh; "$BASH" -o history s.sh 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; }
runi() { rm -f "$HISTFILE"; printf '%s\n' "$@" | "$BASH" --norc -i 2>/dev/null; }
run ': a' '' 'for i in 1 2; do' '  : $i' 'done' 'cat <<E' 'x' 'E' ': c # c' 'set +o history' ': hidden' 'set -o history' 'history'
HISTCONTROL=ignoreboth run ' : sp' ': d' ': d' 'history'
# The dialectsh usage line omits history -n and -p.
run 'history -s -- -x y; history | tail -n 1' 'history -s -x; echo $?' 'history -d-1; echo $?' 'history -a -w; echo $?' 'history -sp a b; history | tail -n 1' 'history -s -1; echo $?' 'history -d -- -1; echo $?' 'history -dx; echo $?' 'echo one' 'history -c -s z' 'history' |
  sed '/^history: usage:/s/-anrw \[filename\] or history -ps/-a|-r|-w [filename] or history -s/'
run ': a' 'HISTTIMEFORMAT="[%Y] "' 'history 1 | sed "s/$(date +%Y)/Y/"' 'history -w' 'grep -c "^#[0-9]*$" "$HISTFILE"'
printf '#1700000000\n: old\n' > h2; run 'history -r h2' 'HISTTIMEFORMAT="%s|"; history 2'
printf '#1700000000\necho one\necho two\n#1700000001\necho three\n' > mixed
for init in ':' 'HISTTIMEFORMAT="%F "'; do
  HISTTIMEFORMAT='%F ' "$BASH" --norc -c "$init; history -r mixed; history -d 1; unset HISTTIMEFORMAT; history -w clean"
  cat clean
done
unset HISTTIMEFORMAT
"$BASH" --norc -c 'HISTTIMEFORMAT="%F " history -r mixed; history -d 1; history -w clean'
cat clean
runi 'HISTIGNORE="&:ls*:[ ]*"' ': a' ': a' 'ls >/dev/null' ' : sp' ': b' 'set +o history' ': hidden' 'set -o history' 'history'
HISTCONTROL=ignoredups runi ': a' ': b' 'fc -l' 'fc -l'
HISTCONTROL=ignorespace runi 'echo first' 'echo second' ' fc -s' 'history'
runi 'echo DRAFT >report' 'echo Done!; echo after' 'cat report'
runi "cat > saved <<'END'" 'echo OLD >report' 'END' 'echo DRAFT >report' 'echo OK # !1' 'cat report' 'echo word#!2:$'
runi 'echo prior' "echo \"\$(printf '%s' '!!')\""
runi 'echo prior' "echo \"\$(case x in x) echo '!!';; esac)\""
printf '%s\n' 'echo a' 'echo b' 'echo c' > "$HISTFILE"
printf '%s\n' 'history -c' 'echo OLD >report' 'echo DRAFT >report' '!2' 'cat report' | HISTSIZE=3 "$BASH" --norc -i 2>/dev/null
runi 'echo local' 'history -w copy' 'exit'
cat copy "$HISTFILE"
for args in "" "-1" "0" "2" "3" "9" "1 4" "9 1" "3 1" "-9 -1" "cmd" ": c" "c 3" "-r 1 2" "-- -1" "-- -9223372036854775808"; do run ': c1' ': c2' ': c3' "fc -l $args" 'echo rc=$?'; done
cd /; rm -r "$d"
