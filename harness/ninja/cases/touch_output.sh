cat > build.ninja <<'E'
rule r
  command = echo r $out; cp $in $out
build b: r a
build c: r b
E
echo x > a
n -j1
tick; touch b
n -j1
n -j1
