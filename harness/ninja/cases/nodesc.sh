cat > build.ninja <<'E'
rule r
  command = touch $out
build a: r
build b c: r a
E
n -j1
