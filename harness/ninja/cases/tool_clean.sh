cat > build.ninja <<'E'
rule cc
  command = touch $out $out.d
  depfile = $out.d
rule unused
  command = true
rule rsp
  command = touch $out
  rspfile = $out.rsp
  rspfile_content = $in
build a.o: cc a.c
build b.o: cc b.c
build lib: rsp a.o b.o
E
touch a.c b.c
n -j1
n -t clean b.o
ls
n -t clean
ls
n -j1
n -t clean -r missing
n -t clean -r unused
n -t clean -r missing cc 2>&1
ls
