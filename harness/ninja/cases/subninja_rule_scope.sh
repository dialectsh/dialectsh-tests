cat > build.ninja <<'E'
subninja sub.ninja
build t: s
E
cat > sub.ninja <<'E'
rule s
  command = touch $out
E
n -j1
