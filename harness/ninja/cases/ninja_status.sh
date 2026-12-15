cat > build.ninja <<'E'
rule r
  command = touch $out
  description = R $out
build a: r
build b: r
E
NINJA_STATUS='%s/%t %u %f %r %% ' n -j1
