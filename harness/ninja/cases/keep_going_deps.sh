cat > build.ninja <<'E'
rule ok
  command = touch $out
rule bad
  command = exit 2
build f: bad
build g: ok f
build h: ok
build all: phony g h
E
n -j1 -k 0 all
n -j1 -k 0 all
