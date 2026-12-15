# compgen generates as bash does; complete keeps and prints specifications in bash's table order; compopt
d=$(mktemp -d) && cd "$d" || exit
mkdir d0 d1 bin; touch a b c .h bin/tool1 bin/tool2 bin/notx; chmod +x bin/tool1 bin/tool2
compgen -f | sort; compgen -f . | sort; compgen -d | sort; compgen -f d | sort; compgen -f ./ | sort; compgen -G '*'; compgen -G '[ab]'
compgen -W '"a b" c x{1,2} $HOME' | sed "s|$HOME|H|"; compgen -W 'alpha beta gamma' -- b; compgen -W '* a;b'
x='p q'; compgen -W '$x r $(echo s t)'; IFS=, compgen -W 'a,b c'
compgen -W 'ba bb bc' -X '*a'; compgen -W 'ba bb bc' -X '!*a'; compgen -W 'ab b' -X '&*' a
compgen -P '<' -S '>' -o plusdirs -W x | sort; compgen -o dirnames -W x zz; compgen -o default -W zz a
compgen -W 'x y' z; echo "st=$?"; compgen; echo "st=$?"
compgen -Q; echo "st=$?"; compgen -A nosuch; echo "st=$?"; compgen -o nosuch; echo "st=$?"
cgvar_one=1 cgvar_two=2; export cgvar_ex=3; declare -A cgvar_arr; declare -a cgvar_ind=(1)
compgen -v cgvar_; compgen -e cgvar_; compgen -A arrayvar cgvar_
cg_f() { :; }; cg_g() { :; }; compgen -A function cg_
alias cgal1=x cgal0=y; compgen -a cgal
PATH=$d/bin compgen -c tool | sort; PATH=$d/bin compgen -c ech; compgen -c ./bin/t | sort
compgen -k | head -4; compgen -b | head -4; compgen -A setopt | head -3; compgen -A shopt | head -3
compgen -A signal | head -3; compgen -A signal | tail -4; compgen -A helptopic | head -4
compgen -A builtin ec; compgen -A enabled ec; compgen -A disabled; echo "st=$?"
cg_r() { COMPREPLY=(r1 r2); }; compgen -F cg_r x; compgen -C 'echo one two' x
compgen -V cgv -W 'v1 v2' v; declare -p cgv
complete -W 'a b' foo; complete -p foo
complete -F _f -o nospace -o filenames foo bar; complete -A function -A variable -P p -S s -X '!x*' -G '*.c' -C cmd baz
complete -abcdefgjksuv qux; complete -o bashdefault -o default -o dirnames -o noquote -o nosort -o plusdirs quux
complete -D -F _d; complete -E -W x; complete -I -F _i; complete -W "it's" q
for n in git ls cd make ssh tar grep; do complete -F _g $n; done
complete -p; complete
complete -p nosuch; echo "st=$?"; complete -r foo; complete -p foo; echo "st=$?"; complete -r zz; echo "st=$?"
compopt -o nospace bar; complete -p bar; compopt +o nospace +o filenames bar; complete -p bar
compopt -o nospace; echo "st=$?"; compopt -o nospace nosuch; echo "st=$?"
complete -W x; echo "st=$?"; complete -F f -- -x; complete -p -- -x
complete -r; complete -p; echo "st=$?"
cd / && rm -rf "$d"
