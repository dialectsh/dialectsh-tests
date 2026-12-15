cat > build.ninja <<'E'
rule r
  command = echo $in > out.txt
build o: r a,b a@b a=b a+b a%b a'q a~b
E
touch 'a,b' 'a@b' 'a=b' 'a+b' 'a%b' "a'q" 'a~b'
n -j1 -v
cat out.txt
