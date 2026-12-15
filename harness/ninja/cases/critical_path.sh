cat > build.ninja <<'E'
rule r
  command = touch $out
  description = R $out
build x: r
build z: r
build y: r z
build w: r y
build goal: r x w
build p: r
build q: r p
build all: phony goal q
E
n -j1 all
