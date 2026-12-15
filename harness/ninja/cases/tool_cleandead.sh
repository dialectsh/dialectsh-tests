cat > build.ninja <<'E'
rule r
  command = echo $out > $out
build a: r
build b: r
E
n -j1
printf 'rule r\n  command = echo $out > $out\nbuild a: r\n' > build.ninja
n -t cleandead
ls
n -t recompact
cut -f4 .ninja_log
