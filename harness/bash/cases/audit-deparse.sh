# declare -f text that must read back to the same function
f() { echo "$( (echo hi) )" $( (echo a);echo b ) "$(  ( echo c ) )"; }
declare -f f; eval "$(declare -f f)"; f
g() { cat; } <<'END'
payload $HOME
END
g; declare -f g; d=$(declare -f g); unset -f g; eval "$d"; g
h() { cat <<E &
data
E
wait; }; declare -f h; eval "$(declare -f h)"; h
k() { cat <<E & echo x; }; declare -f k
late
E
k; wait
r() { echo old; }; readonly -f r; export -f r
r() { echo new; } 2>/dev/null; r; declare -f r
bash -c r; unset -f r; echo "unset=$?"
# $'...' shows as the text it stands for, single-quoted
f(){ echo $'a\tb' $'it\x27s' x$'y'$(echo q)z "$'q'" $'\e'; }; declare -f f | od -c | sed 's/  */ /g'
