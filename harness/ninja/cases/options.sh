cat > build.ninja <<'E'
rule r
  command = touch $out
build a: r
E
mkdir sub; cp build.ninja sub/
cp build.ninja other.ninja
n --version
n -C sub -j1
n -f other.ninja -j1 a
n -j1 --quiet
n -f missing.ninja
n -j x
