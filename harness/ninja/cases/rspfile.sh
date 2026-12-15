cat > build.ninja <<'E'
rule link
  command = cat $out.rsp > $out
  rspfile = $out.rsp
  rspfile_content = $in_newline
build lib: link a b c
build bad: link x
  command = false
E
touch a b c x
n -j1 lib
ls
cat lib
n -j1 bad
ls
