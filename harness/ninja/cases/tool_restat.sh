cat > build.ninja <<'E'
rule r
  command = cp $in $out
build b: r a
E
echo 1 > a
n -j1
tick; touch a b
n -t restat b
n -j1
