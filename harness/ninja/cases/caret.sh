cat > build.ninja <<'E'
rule r
  command = echo $out; touch $out
build a.o: r a.c
build b.o: r b.c
E
touch a.c b.c
n -j1 a.c^
