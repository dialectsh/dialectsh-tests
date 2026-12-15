# W7-24: "$@[i,j]" keeps words apart; ${@:n} counts $0 as the 0th
set -- a b c d
print -rl -- "$@[1,2]"
print -rl -- "${@[2,3]}"
print -rl -- $@[2,-1]
print -rl -- "$*[1,2]"
print -rl -- "${@:1}"
print -rl -- "${@:2:2}"
print -rl -- ${@:$#}
print -rl -- "${*:2}"
print -rl -- "${argv:1}"
print -rl -- "${argv[@]:1:2}"
print -rl -- "$argv[2,3]"
print -rl -- "${@:0:2}"
f() { print -rl -- "${@:1}" "$@[1]"; }; f x y
