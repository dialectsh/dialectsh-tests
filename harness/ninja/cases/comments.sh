cat > build.ninja <<'E'
# a comment
rule r
  # inside a rule
  command = echo $out > $out
# between
build a: r

build b: r
  # in a build
  x = 1
E
n -j1
