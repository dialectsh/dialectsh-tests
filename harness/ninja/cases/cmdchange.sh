cat > build.ninja <<'E'
flags = -a
rule r
  command = echo $flags > $out
build o: r
E
n -j1
n -j1
sed 's/-a/-b/' build.ninja > b.tmp; mv b.tmp build.ninja
n -j1
cat o
