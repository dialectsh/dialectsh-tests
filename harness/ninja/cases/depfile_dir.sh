# the depfile's directory is made before the command runs
cat > build.ninja <<'N'
rule cc
  command = echo built $out; touch $out; echo "$out: $in" > $depfile
  depfile = deps/$out.d
build out: cc in
N
touch in
n -j1
n -j1
cat > build.ninja <<'N'
rule cc
  command = echo built $out; touch $out; echo "$out: $in" > $depfile
  depfile = deps2/$out.d
  deps = gcc
build out2: cc in
N
n -j1
n -j1
