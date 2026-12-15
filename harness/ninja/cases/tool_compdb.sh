cat > build.ninja <<'E'
rule cc
  command = cc -c "$in" -o $out
rule link
  command = cc $in -o $out
build a.o: cc a.c
build b.o: cc b.c
build prog: link a.o b.o
build none: cc
E
n -t compdb
n -t compdb cc
n -t compdb nosuch
