cat > build.ninja <<'E'
rule r
  command = echo r $out; touch $out
build dir.stamp: r
build a: r || dir.stamp
E
n -j1
n -j1
tick; touch dir.stamp
n -j1
