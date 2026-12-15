cat > build.ninja <<'E'
rule r
  command = echo r $out; cat $in > $out
build alias: phony src
build out: r alias
build empty: phony
build out2: r empty
E
echo 1 > src
n -j1
n -j1
tick; echo 2 > src
n -j1
