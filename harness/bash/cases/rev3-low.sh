# subscripts with blanks, ~ case toggling, messages, BASH_COMMAND, EPIPE and EXIT, PPID of sh
declare -A h; h[a b]=1; h[g h]+=4; echo "${!h[@]} ${h[g h]}"; a[1 + 1]=5; echo ${a[2]}; echo h[x y]=1
h[e]=3 env | grep -c '^h\['; b[1]=2 true; echo "b=${b[1]}"
s=aBc; echo ${s~} ${s~~} ${s~[ab]} ${s~~[bc]}; c=(xY Zz); echo ${c[@]~} ${c[@]~~}
f=$(mktemp); set -C; echo x 2>/dev/null > "$f"; echo "nc=$?"; set +C; rm -f "$f"
a=(1 2); echo "${a[-5]}x"; a[-5]=1; echo notreached
return; echo "ret=$?"
trap 'echo "cmd: $BASH_COMMAND"' ERR; true | false; g() { true | false; }; g; true | { false; }; trap - ERR
{ trap 'echo T1 >&2' EXIT; while :; do echo y; done; } | head -1; echo "ps=${PIPESTATUS[*]}"
p=$(sh -c 'echo $PPID'); [ "$p" = "$$" ] && echo ppid-ok
