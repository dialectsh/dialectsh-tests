# help's synopses and its no-match error; kill -l of the trap pseudo
# signals; ${a@a} of an empty array under set -u; "${r[@]}" of a nameref to an element; a fatal error in a sourced
# startup file ends that file only
help -s pwd cd; echo "st=$?"
help -s 'unal*'; echo "st=$?"
help -s 'unse?' un; echo "st=$?"
help zzz-no-such 2>/dev/null; echo "st=$?"
help -s '[['; echo "st=$?"
for s in ERR err DEBUG RETURN SIGERR; do kill -l "$s" 2>&1; echo "st=$?"; done
"$BASH" -c 'set -u; a=(); echo "${a@a}"' 2>&1 | sed "s,^[^ ]*: line,bash: line,"; echo "st=$?"
"$BASH" -c 'set -u; a=([1]=x); echo "${a@a}"; x=; echo "<${x@a}>"; declare -A A=(); echo "${A[@]@a}"; echo "${A@a}"' 2>&1 | sed "s,^[^ ]*: line,bash: line,"
a=(x y); declare -n r='a[0]'; printf '<%s>' "${r[@]}"; echo; printf '<%s>' "${r}"; echo
printf 'echo one\nset -u\necho "$nope"\necho two\n' > rc
printf 'echo after\n' > main.sh
"$BASH" --rcfile rc -i main.sh 2>&1 </dev/null | sed "s,^[^ ]*: ,bash: ,; /terminal process group/d"
rm -f rc main.sh
