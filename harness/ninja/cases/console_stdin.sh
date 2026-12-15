# a console job reads the build's standard input; another job reads an empty one
cat > build.ninja <<'N'
rule c
  command = read x; echo "console got $$x"; touch $out
  pool = console
rule r
  command = if read x; then echo "plain got $$x"; else echo plain got eof; fi; touch $out
build a: c
build b: r a
N
echo hello | n -j1
