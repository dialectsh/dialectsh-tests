cat > build.ninja <<'E'
rule r
  command = echo making $out; touch $out
  description = R $out
rule f
  command = echo failing $out; exit $code
  description = F $out
build a: r
build b: f
  code = 3
build c: r b
build d: f
  code = 5
build e: r
E
n -j1
n -j1 -k 0
n -j1 -k 2
n -j1 -k 1 a e
