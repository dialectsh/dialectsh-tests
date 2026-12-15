# PATH entries naming the working directory ("", ".", "./", a link to it): a command found after one is looked for
# as ./NAME again each time; a relative hashed path that is gone is searched for again; dir/ gives dir/NAME
d=$(mktemp -d); cd "$d"; mkdir -p a b fb; ln -s . b/self
printf '#!/bin/sh\necho "prog in a 0=$0"\n' > a/prog; printf '#!/bin/sh\necho "prog in fb 0=${0#$D/}"\n' > fb/prog; chmod +x a/prog fb/prog
for t in 'PATH=":$PWD/fb"; cd a; prog; hash -t prog; cd ../b; prog; cd ../a; prog; hash -t prog' 'PATH="./:$PWD/fb"; cd b; prog; cd ../a; prog; hash -t prog; cd ../b; prog' 'PATH="./a//"; prog; PATH=.//a; hash -r; prog' 'for f in ./ ./. .// ../b ./sub .hidden ./self; do PATH="$f:$PWD/fb"; hash -r; cd b; prog; cd ../a; prog; h=$(hash -t prog); echo "${h#$D/}"; cd ..; done'; do
  D=$d "$BASH" -c "$t" 2>&1; done
cd /; rm -r "$d"
