# rule and pool names may be keywords
cat > build.ninja <<'N'
pool pool
  depth = 1
rule build
  command = echo ran $out; touch $out
  pool = pool
rule default
  command = echo dflt $out; touch $out
build out: build
build out2: default out
default out2
N
n -j1
