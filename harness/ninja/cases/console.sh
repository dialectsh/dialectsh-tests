cat > build.ninja <<'E'
rule c
  command = echo console $out; touch $out
  pool = console
  description = CON $out
rule r
  command = echo plain $out; touch $out
  description = R $out
build a: c
build b: r a
E
n -n -j1
n -n -v -j1
n -n --quiet
n -j1
