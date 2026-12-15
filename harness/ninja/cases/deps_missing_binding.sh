cat > build.ninja <<'E'
rule cc
  command = touch $out
  deps = gcc
build a.o: cc
build b.o: cc
  depfile = $unset
E
n -n a.o
n a.o
n a.o
n b.o
