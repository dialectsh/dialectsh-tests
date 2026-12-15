# exit in a string context (-c, eval, source, $( ), subshell) undoes its redirections before the EXIT trap;
# at a script's top level and in a function body they stay
bash -c 'trap "echo bye" EXIT; exit 4 >/dev/null'; echo "rc=$?"
x=$( trap 'echo bye1' EXIT; exit 3 >/dev/null ); echo "[$x]"
t=$(mktemp); printf 'trap "echo bye5" EXIT; exit 3 >/dev/null\n' > "$t"
( . "$t" ); printf 'a\nb\n' > "$t"
bash -c 'trap "read x; echo got=\$x" EXIT; while read l; do exit 8; done <"$1"' _ "$t" </dev/null
printf 'trap "echo file" EXIT\nexit 3 >/dev/null\n' > "$t"; bash "$t"; echo "file rc=$?"
bash -c 'f(){ trap "echo fn" EXIT; exit 3 >/dev/null; }; f'; echo "[fn]"
bash -c 'trap "echo grp" EXIT; { exit 3; } >/dev/null'
bash -c 'trap "trap \"echo second\" EXIT; echo first" EXIT; exit 2'; echo "rc=$?"
bash -c 'f(){ trap "echo in; return 9" EXIT; exit 3; }; f'; echo "rc=$?"
bash -c 'f(){ trap "echo ret" RETURN; exit 1; }; trap "echo ex" EXIT; f'
rm -f "$t"
