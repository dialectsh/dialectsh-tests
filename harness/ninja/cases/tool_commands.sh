cat > build.ninja <<'E'
rule cc
  command = cc -c $in -o $out
rule link
  command = cc $in -o $out
build a.o: cc a.c
build b.o: cc b.c
build prog: link a.o b.o
build all: phony prog
E
n -t commands
n -t commands b.o
n -t commands -s prog
