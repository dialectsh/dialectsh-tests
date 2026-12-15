# restat behind a phony alias: the alias takes the time of its input again when the restat cleans it
cat > build.ninja <<'N'
rule keep
  command = echo ran $out; [ -f $out ] || cp $in $out
  restat = 1
rule r
  command = echo ran $out; cat mid > $out
build mid: keep src
build alias: phony mid
build final: r alias
N
echo 1 > src
n -j1
touch -d 2000-01-03 mid; touch -d 2000-01-02 final; tick; touch src
n -j1
n -j1
