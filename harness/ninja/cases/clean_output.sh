cat > build.ninja <<'E'
rule gen
  command = touch $out
rule cc
  command = touch $out $out.d api.map
  depfile = $out.d
build api.c api.h: gen
build api.o | api.map: cc api.c
build all: phony api.o
E
n -j1
n -t clean api.c
ls
n -j1
n -t clean all
ls
n -j1
n -t clean api.c api.h
ls

cat >build.ninja <<'E'
rule configure
  command = touch $out
  generator = 1
rule compile
  command = touch $out
build config config.h: configure
build main.o: compile config.h
build all: phony main.o
E
touch config config.h main.o
n -t clean all
ls config*
