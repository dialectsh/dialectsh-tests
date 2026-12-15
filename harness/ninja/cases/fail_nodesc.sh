cat > build.ninja <<'E'
rule f
  command = echo out; echo err >&2; false
build x: f
E
n -j1
