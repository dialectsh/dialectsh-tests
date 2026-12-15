cat > build.ninja <<'E'
rule r
  command = touch $out
build check: r src
build out: r src |@ check
E
n -t query out check
