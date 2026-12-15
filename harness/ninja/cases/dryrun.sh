cat > build.ninja <<'E'
rule cc
  command = echo cc $in > $out
build a.o: cc a.c
build b.o: cc b.c
rule link
  command = cat $in > $out
build prog: link a.o b.o
E
touch a.c b.c
n -n -j1
ls
n -j1
n -n -j1
tick; touch b.c
n -n -j1
n -j1
