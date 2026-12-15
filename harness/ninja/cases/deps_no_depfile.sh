cat > build.ninja <<'E'
rule cc
  command = echo built $out; touch $out
  depfile = $out.d
  deps = gcc
build a.o: cc a.c
E
touch a.c
n -j1
n -j1
tick; touch a.c
n -j1
