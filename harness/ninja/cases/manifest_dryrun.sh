cat > build.ninja <<'E'
rule regen
  command = cp next build.ninja
  generator = 1
  pool = console
build build.ninja: regen next
rule compile
  command = echo OLD
build app: compile
default app
E
cp -p build.ninja next
n -n
tick
sed 's/OLD/NEW/' build.ninja > next
n -n
n -n app
