cat > build.ninja <<'E'
rule cp
  command = cp $in $out
  description = COPY $in -> $out
build out.txt: cp in.txt
E
echo hello > in.txt
n -j1
n -j1
tick; echo again > in.txt
n -j1
cat out.txt
