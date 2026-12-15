# a negative offset into an associative array
# counts from one past its end, @a and @A of a reference with no target are empty, and ** under globstar lists no
# hidden names unless a component starts with a dot or dotglob is on
"$BASH" -c 'for o in -1 -2 -3 -4; do declare -A h=([k]=v [j]=w); set -- "${h[@]: $o}"; echo -n "$# "; unset h; declare -A h=([k]=v); set -- "${h[@]: $o}"; echo -n "$# "; unset h; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n p; printf '"'"'<%s>'"'"' "${p@a}" "${p@A}" "${p@Q}"; declare -rn q; printf '"'"'<%s>'"'"' "${q@a}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'd=$(mktemp -d); cd "$d" && mkdir -p d/.h .hd && touch .x a d/.y d/b d/.h/c .hd/e; shopt -s globstar nullglob; echo **/*; echo **/*y; p='"'"'**/*y tail'"'"'; echo $p; echo **/.*; echo d/**/*; shopt -s dotglob; echo **/*; cd / && rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
