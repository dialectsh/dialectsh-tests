cat > build.ninja <<'E'
rule cc
  command = cc @$out.rsp -o $out
  rspfile = $out.rsp
  rspfile_content = -c $in -O2
build a.o: cc a.c
E
n -t compdb
n -t compdb -x
