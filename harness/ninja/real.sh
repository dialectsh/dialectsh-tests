#!/bin/sh
# SPDX-License-Identifier: MIT
# t/ninja/real.sh [name ...]: real generated build.ninja files under ninja 1.13 and dialectsh-ninja.
# Each project's source is copied once into a temp dir and configured twice (cmake -G Ninja, or meson), once with
# each tool as the make program, into REF/b and DSH/b. Then, for each tool: a parallel build (-j8 -v), a second run
# (normally "no work to do"), a header touched in the shared source and a third run (-j1 -v). Compared, with the build
# dirs written as @B@: the status of each run, the set of commands each ran, the files each build dir holds.
# Sources: REAL_EXTRA (default COMPAT_REAL_SOURCES): zlib, zstd, pcre2, md4c, xz (cmake); MESON_SRC: a meson
# project (needs meson on PATH); NINJA_SRC: ninja's own source, built from its configure.py's build.ninja.
H=$(realpath "$(dirname "$0")/../..")
REF=${NINJA_REF:-$(command -v ninja)}; DSH=$H/.tmp/frontends/dialectsh-ninja
X=${REAL_EXTRA:-${COMPAT_REAL_SOURCES:-$H/.tmp/real-sources}}
T=$(mktemp -d "${TMPDIR:-/tmp}/ninja-real.XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$T/cache}
mkdir -p "$T/rbin" "$T/dbin"; ln -s "$REF" "$T/rbin/ninja"; ln -s "$DSH" "$T/dbin/ninja"
# name | kind (cmake, meson, ninja) | source | dir inside it | header to touch
cases="zlib|cmake|$X/zlib|.|zutil.h
zstd|cmake|$X/zstd|build/cmake|lib/common/mem.h
pcre2|cmake|$X/pcre2|.|src/pcre2_internal.h
md4c|cmake|$X/md4c|.|src/md4c.h
xz|cmake|$X/xz|.|src/liblzma/common/common.h
meson|meson|${MESON_SRC:-}|.|${MESON_TOUCH:-}
ninja|ninja|${NINJA_SRC:-}|.|src/graph.h"
only="$*"; pass=0; fail=0; failed=
cmds() { grep '^\[[0-9]*/[0-9]*\] ' "$1" | sed 's/^\[[0-9]*\/[0-9]*\] //' | sed "s|$T/ref|@B@|g; s|$T/dsh|@B@|g" | LC_ALL=C sort; }
files() { (cd "$1" && find . -type f ! -name .ninja_log ! -name .ninja_deps ! -name '*.log' ! -name CMakeCache.txt ! -path '*/CMakeFiles/CMakeConfigureLog.yaml' ! -path './meson-*' | LC_ALL=C sort); }
echo "$cases" | while IFS='|' read -r name kind src sub touch; do
  [ -n "$only" ] && case " $only " in *" $name "*) ;; *) continue;; esac
  [ -n "$src" ] && [ -d "$src" ] || { echo "skip $name (no source)"; continue; }
  rm -rf "$T/src" "$T/ref" "$T/dsh"; cp -R "$src" "$T/src"; mkdir -p "$T/ref" "$T/dsh"
  ok=1; why=
  for side in ref dsh; do
    bin=$T/rbin; [ $side = dsh ] && bin=$T/dbin
    (
      ulimit -v 4000000; ulimit -u 2000
      cd "$T/$side" || exit 1
      export PATH="$bin:$PATH"
      case $kind in
        cmake) timeout 60 cmake -G Ninja -S "$T/src/$sub" -B b -DCMAKE_MAKE_PROGRAM="$bin/ninja" -DCMAKE_BUILD_TYPE=Release > cfg.log 2>&1 || { echo "configure failed" > status; exit 1; } ;;
        meson) timeout 60 meson setup b "$T/src/$sub" > cfg.log 2>&1 || { echo "configure failed" > status; exit 1; } ;;
        ninja) mkdir b && (cd b && timeout 60 python3 "$T/src/configure.py" > ../cfg.log 2>&1) || { echo "configure failed" > status; exit 1; } ;;
      esac
      timeout 60 ninja -C b -j8 -v > run1 2>&1; echo "run1 $?" > status
      timeout 60 ninja -C b -v > run2 2>&1; echo "run2 $?" >> status
    )
  done
  cmp -s "$T/ref/status" "$T/dsh/status" || { ok=0; why="$why status"; }
  # the second run: what ninja reruns too (the cmake build of zstd has always-run symlink steps), usually nothing
  cmds "$T/ref/run2" > "$T/c.r"; cmds "$T/dsh/run2" > "$T/c.d"; cmp -s "$T/c.r" "$T/c.d" || { ok=0; why="$why second-run"; }
  n2=$(wc -l < "$T/c.d")
  cmds "$T/ref/run1" > "$T/c.r"; cmds "$T/dsh/run1" > "$T/c.d"; cmp -s "$T/c.r" "$T/c.d" || { ok=0; why="$why commands"; }
  files "$T/ref/b" > "$T/f.r"; files "$T/dsh/b" > "$T/f.d"; cmp -s "$T/f.r" "$T/f.d" || { ok=0; why="$why files"; }
  n1=$(wc -l < "$T/c.d")
  if [ -n "$touch" ]; then
    sleep 0.05; touch "$T/src/$touch"
    for side in ref dsh; do bin=$T/rbin; [ $side = dsh ] && bin=$T/dbin
      ( ulimit -v 4000000; ulimit -u 2000; cd "$T/$side" && PATH="$bin:$PATH" timeout 60 ninja -C b -j1 -v > run3 2>&1; echo "run3 $?" >> status ); done
    cmds "$T/ref/run3" > "$T/c.r"; cmds "$T/dsh/run3" > "$T/c.d"; cmp -s "$T/c.r" "$T/c.d" || { ok=0; why="$why touch-commands"; }
    tail -1 "$T/ref/status" > "$T/s.r"; tail -1 "$T/dsh/status" > "$T/s.d"; cmp -s "$T/s.r" "$T/s.d" || { ok=0; why="$why touch-status"; }
    n3=$(wc -l < "$T/c.d")
  fi
  if [ $ok = 1 ]; then echo "ok   $name ($n1 commands, $n2 on the second run, $n3 after touching $touch)"
  else echo "BAD  $name:$why"; [ -n "${KEEP:-}" ] && { rm -rf "$KEEP/$name"; mkdir -p "$KEEP/$name"; cp -R "$T/ref" "$T/dsh" "$T"/c.? "$T"/f.? "$KEEP/$name/"; }; fi
done
