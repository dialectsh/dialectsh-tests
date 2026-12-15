# a here-document's $* and ${name[*]op} are
# joined by a space where a list of $@ or ${name[@]} was expanded in it, before or after, else by IFS's first
# character; a $@ in the word of a ${name:-word} not taken does not count
"$BASH" -c 'IFS=:; set -- ax ay; a=(ax ay); b=(); v=1
cat <<E
1 $* ${v:-$@}
2 $* ${u:-$@}
E
cat <<E
3 ${a[@]}|${a[*]#a} ${*#a}
E
cat <<E
4 ${a[*]}|${a[@]#a} ${a[*]}
E
cat <<E
5 $* ${b[@]} ${!a[*]}
E
cat <<E
6 $* ${a[@]+q} ${#a[@]} ${a[*]/a/b} $(echo "$*")
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- '"'"'a  b'"'"' c; a=(p q)
for IFS in '"'"''"'"' '"'"' :'"'"' '"'"' '"'"'; do
cat <<E
<$* ${a[*]#p} $@>
E
cat <<E
<$* ${a[*]#p}>
E
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
