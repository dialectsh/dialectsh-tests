# SPDX-License-Identifier: MIT
mkdir build
cat >build/build.ninja <<'E'
rule cc
  command = cc -c $in -o $out
rule check
  command = echo OK
build main.o: cc ../main.c
build test: check
E
n --quiet -C build test
n -C build -t compdb cc
n -C build -t commands test
n -C build test
