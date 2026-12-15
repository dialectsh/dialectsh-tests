# mapfile -C/-c callbacks (index and value appended, before the assignment), bad quantum, bad -u fd
printf '1\n2\n3\n4\n5\n' > in
mapfile -t -C 'echo cb' -c 2 x < in; echo "x=${x[*]}"
mapfile -C 'f() { echo "[$1|$2]"; }; f' x < in
cb() { echo "cb $1 ${2%$'\n'}"; x[99]=set; }; mapfile -t -C cb -c 1 -O 10 y < in; echo "${!y[@]}"
mapfile -C cb -c 0 z < in; echo "rc=$?"
mapfile -u 9 w; echo "rc=$?"
mapfile -n 2 -s 1 -t -C cb -c 1 v < in; echo "${v[*]}"
mapfile -c 2 v < in; echo "rc=$? ${#v[@]}"
printf "1\n2\n" | { cb(){ printf "<%s>" "$@"; echo; }; mapfile -t -C cb -c 1 x; }; mapfile -C "cb a" -c 1 y < <(printf "p q\n"); mapfile -t -C cb -c 1 -d , z < <(printf "a,b"); mapfile -u -1 q; echo "rc=$?"; rm -f in
