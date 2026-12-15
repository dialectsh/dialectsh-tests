cat > build.ninja <<'E'
rule cc
  command = touch $out
rule link
  command = touch $out
build a.o: cc a.c
build b.o: cc b.c
build prog: link a.o b.o
build all: phony prog
E
n -t targets
n -t targets depth 2
n -t targets depth 0
n -t targets all
n -t targets rule cc
n -t targets rule
