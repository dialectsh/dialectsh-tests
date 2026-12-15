cat > build.ninja <<'E'
rule r
  command = echo $out; touch $out
build a: r
build b: r
build c: r
build all: phony a b
default c
E
n -j1
n -j1 all
n -j1 all
