cat > build.ninja <<'E'
rule cc
  command = printf '%s: %s \\\n h1.h h2.h\n' $out $in > $out.d; echo built $out; touch $out
  depfile = $out.d
  deps = gcc
  description = CC $out
build a.o: cc a.c
E
touch a.c h1.h h2.h
n -j1
ls
n -j1
tick; touch h1.h
n -j1
rm h2.h
n -j1
n -j1
