# a build log that cannot be written fails the build
cat > build.ninja <<'N'
builddir = /proc/self
rule r
  command = true
build out: r
N
n -j1 2>/dev/null
