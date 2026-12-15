printf 'a\0b c\0' | while IFS= read -r -d '' f; do echo "[$f]"; done
IFS=': ' read -r a b c <<< "x : y:z w"; echo "[$a][$b][$c]"
IFS=, read -r a b <<< ",lead"; echo "[$a][$b]"
IFS=, read -r a b <<< "a,b,"; echo "[$a][$b]"
IFS=, read -r a b <<< "a,b,c,"; echo "[$a][$b]"
IFS=" " read -r a b <<< "a  b  "; echo "[$a][$b]"
read -r a <<< "trail   "; echo "[$a]"
read a b <<< 'x\ y z'; echo "[$a][$b]"
read -t 0.1 v < <(sleep 1); echo "t=$?"
read -t 0 v <<< x; echo "t0=$?"
echo -n "nonl" | { read v; echo "s=$? [$v]"; }
read -N 3 v <<< "a b c"; echo "[$v]"
read -e -r v <<< "e"; echo "[$v]"
IFS=$'\n' read -r -d '' -a lines <<< $'l1\nl2\n\nl4'; declare -p lines
mapfile arr <<< $'a\nb'; declare -p arr
mapfile -d , -t c <<< "1,2,3"; declare -p c
echo "a b" | (read; echo "[$REPLY]")
IFS= read <<< "  sp  "; echo "[$REPLY]"; read <<< "  sp2  "; echo "[$REPLY]"
