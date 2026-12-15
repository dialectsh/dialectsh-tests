# read: -n/-N count characters in a UTF-8 locale (an invalid byte ends one and belongs to it), bytes otherwise;
# a timeout too long for poll; names looked at as they are assigned
cat > /tmp/rd.$$.sh <<'XX'
for t in 9223372036854775807 99999999999999999999; do echo x | { read -t "$t" v; echo "$t: rc=$? v='$v'"; }; done
printf '테스트\n' | { read -r -n 2 x; echo "[$x]"; }
printf '테스트\n' | { read -r -N 2 x; echo "[$x]"; }
printf 'héllo\n' | { read -r -n 3 x; echo "[$x]"; }
printf '\xf0\x9f\x98\x80\xf0\x9f\x98\x80z\n' | { read -r -n 2 x; echo "[$x]"; }
printf '\\\xc3\xa9\xed\x85\x8cx\n' | { read -n 2 x; echo "[$x]"; }
printf '\xc3x\xe9yz\n' | { read -r -n 3 x; echo "[$x]"; read -r y; echo "[$y]"; }
read x -r <<< 'a b'; echo "x=[$x] rc=$?"
read x -- y <<< 'a b'; echo "x=[$x] y=[$y] rc=$?"
read 1x y <<< 'a b'; echo "x=[$x] rc=$?"
printf "\xc3\nab\n" | { read -r -n 3 x; echo "[$x]"; read y; echo "[$y]"; }
XX
for l in C.UTF-8 C; do LC_ALL=$l "$BASH" /tmp/rd.$$.sh 2>&1 | sed "s,^/tmp/rd[^:]*: ,,"; done; rm /tmp/rd.$$.sh
