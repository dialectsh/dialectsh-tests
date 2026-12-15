cat > build.ninja <<'E'
rule r
  command = sleep 0.$d; echo $out; touch $out
  description = R $out
build a: r
  d = 3
build b: r
  d = 1
build c: r a b
  d = 0
E
n -j2
