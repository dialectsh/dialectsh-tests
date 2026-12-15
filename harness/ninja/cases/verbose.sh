cat > build.ninja <<'E'
rule r
  command = echo "$out from $in"; touch $out
  description = R $out
build a: r x
build b: r a
E
touch x
n -v -j1
n -v -j1
