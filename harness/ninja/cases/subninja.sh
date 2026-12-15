cat > build.ninja <<'E'
v = top
rule r
  command = echo [$v] $out; touch $out
build t1: r
include inc.ninja
subninja sub.ninja
build t3: r
E
cat > inc.ninja <<'E'
v = inc
build t2: r
E
cat > sub.ninja <<'E'
v = sub
rule s
  command = echo sub [$v] $out; touch $out
build t4: s
build t5: r
E
n -j1
n -j1 t1
