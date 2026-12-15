# a pool of depth 0 has no limit
cat > build.ninja <<'N'
pool free
  depth = 0
rule r
  command = echo ran $out; touch $out
  pool = free
build a: r
build b: r
N
n -j1 -n
n -j1
