cat > build.ninja <<'E'
rule r
  command = echo [$in] $out; touch $out
build gen.h: r
build a.o: r a.c | dep.txt || gen.h
build prog: r a.o
E
touch a.c dep.txt
n -j1
n -j1
tick; touch dep.txt
n -j1
tick; touch gen.h
n -j1
rm gen.h
n -j1
