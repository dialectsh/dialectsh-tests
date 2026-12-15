cat > build.ninja <<'E'
rule r
  command = echo $out > $out

  description = D
build a: r
E
n -j1
