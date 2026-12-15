# A forced glob check leaves the stamp alone unless the source list changes.
cat > build.ninja <<'E'
rule check
  command = echo check >> seen
  restat = 1
rule regen
  command = echo regen >> seen && touch build.ninja
  generator = 1
build force: phony
build stamp: check force
build build.ninja: regen stamp
rule make
  command = echo built > $out
build result: make
build shared: make stamp
default result
E
touch -r build.ninja stamp
n -j1
n -j1
n -j1 shared
cat seen

# A regular prerequisite shared by the two plans already produced its output.
cat > build.ninja <<'E'
rule prep
  command = echo prepared >> log && touch ready
build ready: prep
rule regen
  command = echo regen >> log
  generator = 1
  restat = 1
build build.ninja: regen ready
rule compile
  command = echo ok > app
build app: compile ready
default app
E
n -j1 --quiet
cat log
