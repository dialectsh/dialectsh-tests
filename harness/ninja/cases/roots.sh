cat > build.ninja <<'E'
rule r
  command = echo $out; touch $out
build a: r
build b: r a
build c: r
E
n -j1
