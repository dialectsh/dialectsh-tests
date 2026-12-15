cat > build.ninja <<'E'
rule cc
  command = echo "$out: $in" > $out.d; exit 1
  depfile = $out.d
  deps = gcc
rule cd
  command = echo "$out: $in" > $out.d; exit 1
  depfile = $out.d
build a.o: cc a.c
build b.o: cd a.c
E
touch a.c
n -j1 -k 0
ls
