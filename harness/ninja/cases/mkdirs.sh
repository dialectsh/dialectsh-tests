cat > build.ninja <<'E'
rule r
  command = echo $out > $out
build d1/d2/a: r
build d3/b: r d1/d2/a
E
n -j1
