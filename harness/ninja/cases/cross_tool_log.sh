cat > build.ninja <<'E'
rule cc
  command = printf '%s: %s h.h\n' $out $in > $out.d; echo cc $out; touch $out
  depfile = $out.d
  deps = gcc
  restat = 1
build a.o: cc a.c
build b.o: cc b.c
E
touch a.c b.c h.h
/usr/bin/ninja -j1 > /dev/null
n -j1
tick; touch h.h
n -j1
/usr/bin/ninja -j1
