cat > build.ninja <<'E'
rule r
  command = echo $out; touch $out
build check: r
build a: r |@ check
build b: r a
E
n -j1 b
n -j1 b

cat > build.ninja <<'E'
rule generate
  command = echo data > $out
rule check
  command = grep expected $in > $out
build app: generate |@ report
build report: check app
build docs: generate
E
n -t targets
n -j1
