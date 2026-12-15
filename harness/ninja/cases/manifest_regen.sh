cat > build.in <<'E'
rule regen
  command = cp build.in build.ninja; echo regenerated
  generator = 1
build build.ninja: regen build.in
rule r
  command = echo VERSION > $out
build a: r
E
cp build.in build.ninja
n -j1
tick; sed 's/VERSION/two/' build.in > build.tmp; mv build.tmp build.in
n -j1
n -j1
cat a
