cat > build.ninja <<'E'
rule r
  command = echo [$out]; touch $out $side
build main.txt | side.txt: r src
  side = side.txt
build use: r side.txt
E
touch src
n -j1
n -j1
rm side.txt
n -j1
