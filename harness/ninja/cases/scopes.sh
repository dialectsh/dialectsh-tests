cat > build.ninja <<'E'
a = top
rule r
  command = echo a=$a b=$b c=$c in=$in out=$out
build x${a}: r y$b
  a = edge
  b = ${a}_b
build zz: r
c = late
build ww: r
E
touch ytop_b
n -n -v -j1
