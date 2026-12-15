shopt -s extglob
x=foo.txt; case $x in @(*.txt|*.md)) echo m1;; esac
[[ $x == !(*.c) ]] && echo m2
echo "[${x%%+([a-z.])}]" "[${x##+([a-z])}]"
[[ a == "@(a)" ]] || echo m3
[[ "@(a)" == "@(a)" ]] && echo m4
[[ "a|b" == a"|"b ]] && echo m5
case "+(x)" in "+(x)") echo m6;; esac
y="a(b)"; echo "${y//"("/-}" "${y%"(b)"}"
p="@(a)"; [[ a == $p ]] && echo m8
shopt -s nullglob; f=(/nonexistent-dir/*.x); echo "n=${#f[@]}"
