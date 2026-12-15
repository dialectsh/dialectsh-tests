# a depfile that is empty or names another target: stale, the output is built again
cat > build.ninja <<'N'
rule cc
  command = echo built $out; touch $out; printf '%s: %s\n' $out $in > $out.d
  depfile = $out.d
build obj.o: cc obj.c
N
touch obj.c
n -j1
n -j1
: > obj.o.d
n -j1
n -j1
echo 'other.o: obj.c' > obj.o.d
n -j1
n -j1
printf 'obj.o: obj.c\nextra.o: obj.c\n' > obj.o.d
n -j1
