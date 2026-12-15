cat > build.ninja <<'E'
rule gen
  command = echo gen $out; touch $out
  generator = 1
rule r
  command = echo r $out; touch $out
build g: gen
build x: r
E
n -j1
sed 's/echo gen/echo GEN/; s/echo r /echo R /' build.ninja > b.tmp; mv b.tmp build.ninja
n -j1
n -j1 -t clean
ls
n -j1 -t clean -g
ls
