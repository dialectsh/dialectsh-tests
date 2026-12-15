cat > build.ninja <<'E'
rule r
  command = echo $out; touch $out
build check: r
build a: r |@ check
build b: r a
E
n -j1 b
n -j1 b
