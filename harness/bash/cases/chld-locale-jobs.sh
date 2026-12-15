# the CHLD trap runs once for each child bash would have had; ${#s}, ${s:o:l}, case changes follow the script's
# locale; jobs in $( ) sees a job that had ended as Done
trap 'echo chld' CHLD
/bin/true
(exit 0)
x=$(echo)
echo | cat
true & wait
true & true & wait
env /bin/true
printenv HOME >/dev/null
bash -c :
f() { /bin/true; }; f
echo fn
true & sleep 0.3 & wait; echo "wait st=$?"
sleep 0.3 & true & wait $!; echo "wait st=$?"; wait
trap - CHLD
s=é
LC_ALL=C.UTF-8; echo "${#s} ${s^^}"
LC_ALL=C; echo "${#s} ${s^^}"; echo "${s:0:1}" | od -An -c
unset LC_ALL
true & sleep 0.2; x=$(jobs); echo "[$x]"; jobs
