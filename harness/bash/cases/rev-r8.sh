for s in 'a,b,' 'a,b,,' 'a,b, ,' 'a,b , ' 'a,,' 'a,' ',' 'a, b ,' '' 'a:b :'; do
IFS=", " read -r a b <<< "$s"; printf "[%s][%s] " "$a" "$b"; IFS=, read -r c d <<< "$s"; printf "[%s][%s] " "$c" "$d"; IFS=, read -ra x <<< "$s"; echo "n=${#x[@]}"
IFS=": " read a b <<< "$s"; echo "[$a][$b]"
done
x='a,b,'; IFS=,; set -- $x; echo $#; x='a,,'; set -- $x; echo $#
IFS=' :' read -r a b <<< 'x y z:'; printf '<%s><%s>\n' "$a" "$b"
IFS=' :' read -r a b <<< 'x yz :'; printf '<%s><%s>\n' "$a" "$b"
