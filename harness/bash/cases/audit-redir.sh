# redirections: ambiguous targets, globs, {var} allocation, failures that bash survives
p="one two"; : > $p; echo "ambig=$?"
echo hi > "$p"; cat "$p"
e=; : > $e; echo "empty=$?"
{ echo x; } > $p; echo "group=$?"
echo z >> {a,b}; echo "brace=$?"
: &> $p; echo "both=$?"
touch job.log; echo ok >*.log; cat job.log
echo n > *.none; ls
touch a1 a2; cat < a*; echo "many=$?"
exec {fd}>a*; echo "fdvar=$?"
exec {out}>out.log {err}>err.log; echo first >&"$out"; cat out.log; echo "$out $err"
: {x}>xa 10>xb; echo "x=$x"
: <missing || echo fallback
exec 3<nofile; echo "exec=$?"
x=f2; echo u >$x; cat <$x
HOME=$PWD; echo t > ~/f1; cat f1
