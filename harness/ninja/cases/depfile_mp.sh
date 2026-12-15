# gcc -MP adds empty-prerequisite rules for each header; ninja ignores them (also with deps = gcc and -MT)
cat > build.ninja <<'N'
rule cc
  command = echo built $out; touch $out; printf '%s: %s x.h\nx.h:\n' $out $in > $depfile
  depfile = $out.d
rule cct
  command = echo built $out; touch $out; printf 'other: %s x.h\nx.h:\n' $in > $depfile
  depfile = $out.d
rule ccg
  command = echo built $out; touch $out; printf '%s: %s x.h\nx.h:\n' $out $in > $depfile
  depfile = $out.d
  deps = gcc
build a.o: cc in
build b.o: ccg in
build c.o: cct in
N
touch in x.h
n -j1 a.o b.o
n -j1 a.o b.o
n -j1 c.o
n -j1 c.o
