cat > build.ninja <<'E'
builddir = out
rule r
  command = echo $out > $out
build out/a: r
build out/sub/b: r
E
n -j1
n -j1
ls out
