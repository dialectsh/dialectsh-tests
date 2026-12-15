cat > build.ninja <<'E'
rule maybe
  command = [ -f $out ] && cmp -s $in $out || cp $in $out; echo ran $out
  restat = 1
  description = MAYBE $out
rule r
  command = echo ran $out; cat $in > $out
  description = R $out
build mid: maybe src
build final: r mid
build other: r src
E
echo 1 > src
n -j1
tick; touch src
n -j1
n -j1
tick; echo 2 > src
n -j1
