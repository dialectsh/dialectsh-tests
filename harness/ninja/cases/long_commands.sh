cat > build.ninja <<'E'
rule r
  command = echo $msg > $out
build a: r
  msg = 0123456789abcdef
build b: r
  msg = 0123456789abcdef0123456789abcdef0123
build c: r
  msg = 0123456789abcdef0123456789abcdef0123456789abcdef0123456789
build d: r
  msg = 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789
build e: r
  msg = 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
build f: r
  msg = x
build g: r
  msg = xyz12
E
n -j1
