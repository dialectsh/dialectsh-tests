command -v cc >/dev/null || exit 0
cat > build.ninja <<'E'
cflags = -O0
rule cc
  command = cc $cflags -MD -MF $out.d -c $in -o $out
  depfile = $out.d
  deps = gcc
  description = CC $out
rule link
  command = cc $in -o $out
  description = LINK $out
build m.o: cc m.c
build u.o: cc u.c
build prog: link m.o u.o
E
printf '#include "h.h"\nint u(void);\nint main(void){return u()+X;}\n' > m.c
printf '#include "h.h"\nint u(void){return X;}\n' > u.c
echo '#define X 0' > h.h
n -j1
./prog; echo $?
n -j1
tick; echo '#define X 1' > h.h
n -j1
./prog; echo $?
