cat > build.ninja <<'E'
rule r
  command = touch $out
build a: r nosuch.c
build b: r
E
n -j1
n -j1 b
n -j1 nothere
