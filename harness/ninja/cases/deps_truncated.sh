# a .ninja_deps cut inside a record: the valid part is kept, what follows is written after it
cat > build.ninja <<'N'
rule cc
  command = echo built $out; touch $out; printf '%s: %s h.h\n' $out $in > $out.d
  deps = gcc
  depfile = $out.d
build a.o: cc a.c
build b.o: cc b.c
N
touch a.c b.c h.h
n -j1
n -j1
size=$(wc -c < .ninja_deps); head -c $((size - 6)) .ninja_deps > t; cat t > .ninja_deps; rm t
n -j1
n -j1
tick; touch h.h
n -j1
n -j1
