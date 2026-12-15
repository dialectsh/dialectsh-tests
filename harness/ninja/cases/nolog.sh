cat > build.ninja <<'E'
rule r
  command = echo r $out; touch $out
build o: r
E
touch o
n -j1
n -j1
