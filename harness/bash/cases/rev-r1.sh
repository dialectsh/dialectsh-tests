cd "$(mktemp -d)"
n=2; echo err >&$n 2>/dev/null; echo "[$(echo e >&$n 2>&1)]"
exec {fd}>f; echo x >&$fd; exec {fd}>&-; cat f
w=out; echo both >&$w; cat out; m=-; echo closed >&$m; echo st=$?
ls
