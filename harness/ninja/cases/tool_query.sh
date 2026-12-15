cat > build.ninja <<'E'
rule cc
  command = touch $out
build a.o: cc a.c | h.h || order
build order: phony
build prog: cc a.o
E
n -t query a.o prog a.c
n -t query nosuch
