# restat with deps = gcc: the mtime before the command decides whether the output changed (the deps record stats it too)
cat > build.ninja <<'N'
rule mk
  command = echo ran $out; cp $in $out; touch -d 2000-01-02 $out; echo "$out: $in" > $out.d
  restat = 1
  deps = gcc
  depfile = $out.d
rule r
  command = echo ran $out; cat $in > $out
build mid: mk src
build final: r mid
N
echo 1 > src
n -j1
touch -d 2000-01-01 mid; touch -d 2000-01-03 final; echo 2 > src
n -j1
cat final
n -j1
