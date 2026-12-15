# set -x: sourced files and traps trace one level deeper; a for (( )) clause without its leading blanks;
# command and builtin trace once; export/readonly under them trace their assignments; # and ~ quoted where they mean something
d=$(mktemp -d); cd "$d" || exit
echo 'echo in' > s.sh
"$BASH" -xc '. ./s.sh; f(){ . ./s.sh; }; f; eval ". ./s.sh"' 2>&1
"$BASH" -xc 'trap "echo e" ERR; false; trap - ERR; trap "echo t" DEBUG; :; trap - DEBUG; trap "echo x" EXIT; :' 2>&1
"$BASH" -xc 'trap "echo s" USR1; kill -USR1 $$; :' 2>&1 | sed 's/[0-9][0-9]*$/N/'
"$BASH" -xc 'for ((  i=0 ;   i<1  ;  i++  )); do :; done; ((  x = 1  ))' 2>&1
"$BASH" -xc 'command echo a; builtin echo b; command -p echo c; command declare a=w; command builtin declare c=w; command export e=w; builtin readonly r=1; command -p export z=1' 2>&1
"$BASH" -xc ': a~b "~" "#" a# a=~ =~x x:~ a:~b ~/x "a b#" x~=' 2>&1
cd / && rm -rf "$d"
