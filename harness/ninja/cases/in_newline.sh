cat > build.ninja <<'E'
rule r
  command = printf '%s\n' "$in_newline" > $out
build o: r a b c
E
touch a b c
n -j1
cat o
