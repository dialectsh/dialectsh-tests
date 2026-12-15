cat > build.ninja <<'E'
name = part
include ${name}.ninja
build x: r
E
printf 'rule r\n  command = echo [$name] $out > $out\n' > part.ninja
n -j1
cat x

mkdir -p sub/dir
ln -s sub/dir active
echo 'include active/../build.ninja' >build.ninja
echo 'build all: phony' >sub/build.ninja
n -n
