# find -mmin/-mtime count as findutils does (asdf: find -mmin +0 for "checked a moment ago");
# also mktemp with fewer than 6 X (asdf: mktemp -dt "name.XXXX")
now=$EPOCHSECONDS
touch fresh
touch -d "@$((now - 30))" half
touch -d "@$((now - 90))" minute
touch -d "@$((now - 3*86400 - 3600))" days
for a in +0 0 -1 1 +1 -2 2; do echo "mmin $a: $(find . -type f -mmin "$a" | sort | tr '\n' ' ')"; done
for a in +0 0 -1 1 +2 -3 3 +3; do echo "mtime $a: $(find . -type f -mtime "$a" | sort | tr '\n' ' ')"; done
rm -f fresh half minute days
d=$(TMPDIR=$PWD mktemp -dt "with space.XXXX") && [[ -d $d && ${d##*/} == "with space."???? ]] && echo dir ok
f=$(mktemp ./f.XXX) && [[ -f $f && $f == ./f.??? ]] && echo file ok
rm -rf "$d" "$f"
mktemp ./g.XX 2>/dev/null; echo "two X: $?"
