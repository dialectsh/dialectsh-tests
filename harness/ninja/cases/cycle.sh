cat > build.ninja <<'E'
rule r
  command = touch $out
build a: r b
build b: r c
build c: r a
E
n -j1
