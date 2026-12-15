cat > build.ninja <<'E'
rule r
  command = echo $
      one $
      two > $out
build a $
    b: r
E
n -j1
cat a
