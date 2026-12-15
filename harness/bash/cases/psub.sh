cat <(echo 1) <(echo 2)
n() { while read -r a; do printf '%s\n' "$a"; done | sort; }
V=$'b\na\nc'
comm -23 <(printf 'a\nx\n') <(n <<<"$V")
f() { cat "$1"; cat <(echo inner); }; f <(echo outer)
while read l; do echo "r $l"; done < <(printf "a\nb\n")
{ cat; } < <(echo grp)
diff <(echo a) <(echo a) && echo same
