cat > build.ninja <<'E'
rule r
  command = echo $out $in > $out
build ./a: r ./x/../b
build b: r
build sub/../c: r a
E
n -j1
n -j1 ./c
n -t targets all
