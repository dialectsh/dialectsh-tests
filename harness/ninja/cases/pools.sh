cat > build.ninja <<'E'
pool one
  depth = 1
rule r
  command = echo start $out; sleep 0.05; echo end $out; touch $out
  pool = one
build a: r
build b: r
build c: r
E
n -j4
