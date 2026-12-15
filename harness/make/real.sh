#!/bin/sh
# SPDX-License-Identifier: MIT
# real Makefiles under GNU make and dsh-make: t/make/real.sh [build dir] [-b] [name ...]
# Each project is copied twice into a temp dir; `make -n ARGS` (and with -b a real build, then the same command again)
# runs in each copy; stdout, stderr and the status must match (the copy's path as @DIR@), and a build must leave the same
# files. Projects: third_party/ here; REAL_EXTRA=dir adds the trees listed below from that dir (zstd, zlib, ... as in
# COMPAT_REAL_SOURCES), only when present. GNU make is a reference only (black box).
# A case may name a command run in both copies first (prep: break a source for a failing or -k build), and one run
# after the second build (touch: a header that generated dependency files name), followed by a third build.
H=$(realpath "$(dirname "$0")/../.."); B=$(realpath "${1:-$H/.tmp/frontends}"); [ $# -gt 0 ] && shift
build=0; [ "$1" = -b ] && { build=1; shift; }
GNU=${GNU_MAKE:-/usr/bin/make}; TP="$H"; X=${REAL_EXTRA:-$H/.tmp/real-sources}
T=$(mktemp -d); mkdir "$T/bin" "$T/gbin"; ln -s "$B/dsh" "$T/bin/make"; ln -s "$GNU" "$T/gbin/make"
# name | source tree | directory inside it | make arguments [| prep | touch]
cases="lua-linux|$TP/lua|src|linux
lua-top|$TP/lua|.|
lua-echo|$TP/lua|src|echo
awk|$TP/awk-build|.|-f makefile
lpeg|$TP/lpeg|.|LUADIR=$TP/lua/src
zstd-lib|$X/zstd|lib|
zstd-lib-a|$X/zstd|lib|libzstd.a
zstd-lib-nomt|$X/zstd|lib|lib-nomt
zstd-programs|$X/zstd|programs|zstd
zlib|$X/zlib|.|
xxhash|$X/xxhash|.|
fzy|$X/fzy|.|
termbox2|$X/termbox2|.|
lfs|$X/luafilesystem|.|
picohttp|$X/picohttpparser|.|
lua-broken|$TP/lua|src|-k linux|printf 'int broken = ;\\n' >> lapi.c; printf 'int broken2 = ;\\n' >> lstring.c|
lua-stop|$TP/lua|src|linux|printf 'int broken = ;\\n' >> lcode.c|
zstd-deps|$X/zstd|lib|libzstd.a||sleep 1; touch common/mem.h
fzy-deps|$X/fzy|.|||sleep 1; touch src/options.h
monocypher|$X/monocypher|.|-f makefile
mbedtls-lib|$X/mbedtls|library|libmbedcrypto.a||sleep 1; touch ../include/mbedtls/aes.h"
only="$*"
norm() { sed "s|$1|@DIR@|g; s|conf_[0-9a-f]\{32\}|conf_@HASH@|g; s|/tmp/GMfifo[0-9]*|@FIFO@|g; s|fifo:[^ ]*dsh-make-[^ ]*|fifo:@FIFO@|g; s|$TP|@TP@|g" "$2"; }
step() { # step NAME ARGS...: both makes in their copies; compare
  n=$1; shift
  (cd "$T/g/$sub" && PATH="$T/gbin:$PATH" timeout 60 make "$@" </dev/null >"$T/g.1" 2>"$T/g.2"; echo "status $?" >"$T/g.3")
  (cd "$T/d/$sub" && PATH="$T/bin:$PATH" timeout 60 make "$@" </dev/null >"$T/d.1" 2>"$T/d.2"; echo "status $?" >"$T/d.3")
  for w in g d; do for f in 1 2 3; do norm "$T/$w" "$T/$w.$f"; done > "$T/$w.out"; done
  if cmp -s "$T/g.out" "$T/d.out"; then return 0; fi
  echo "--- $n: make $*"; diff "$T/g.out" "$T/d.out" | head -${DIFFLINES:-10}; return 1; }
printf '%s\n' "$cases" | while IFS='|' read -r name src sub args prep touch; do
  if [ -n "$only" ]; then case " $only " in *" $name "*) ;; *) continue ;; esac; fi
  case $src in /*) ;; *) echo "skip $name (REAL_EXTRA not set)"; continue ;; esac
  [ -d "$src/$sub" ] || { echo "skip $name (no $src/$sub)"; continue; }
  rm -rf "$T/g" "$T/d"; cp -r "$src" "$T/g"; cp -r "$src" "$T/d"
  [ "$name" = zlib ] && for w in g d; do (cd "$T/$w" && [ -f Makefile ] || ./configure >/dev/null 2>&1); done
  [ -n "$prep" ] && for w in g d; do (cd "$T/$w/$sub" && sh -c "$prep"); done
  ok=1
  eval "set -- $args"
  step "$name dry" -n "$@" || ok=0
  if [ $build = 1 ]; then
    step "$name build" "$@" || ok=0
    for w in g d; do (cd "$T/$w" && find . -type f | sed 's|conf_[0-9a-f]\{32\}|conf_@HASH@|' | sort > "$T/$w.all"); done
    cmp -s "$T/g.all" "$T/d.all" || { echo "--- $name: different files"; diff "$T/g.all" "$T/d.all" | head -10; ok=0; }
    step "$name again" "$@" || ok=0
    if [ -n "$touch" ]; then for w in g d; do (cd "$T/$w/$sub" && sh -c "$touch"); done; step "$name touched" "$@" || ok=0; fi
  fi
  if [ $ok = 1 ]; then echo "ok $name"; else echo "BAD $name"; fi
done
rm -rf "$T"
