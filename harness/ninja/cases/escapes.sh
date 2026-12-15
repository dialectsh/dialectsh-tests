cat > build.ninja <<'E'
rule r
  command = echo "[$in]" "[$out]" "$x" > "$out.txt"
build out$ 1 out$:2: r in$ 1 in$$2
  x = a$$b$ c$
    d
E
touch 'in 1' 'in$2'
n -j1
cat 'out 1.txt' 'out:2.txt'
