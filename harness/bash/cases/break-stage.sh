# break/continue in a loop: a pipeline stage that is a simple command and a command substitution are still in it (the
# stage or substitution ends, silently); a ( ) or a { } stage is not
for i in 1 2; do echo x | break; echo "a$i"; done
for i in 1 2; do (break; echo in); echo "b$i st=$?"; done
for i in 1 2; do (continue; echo in); echo "c$i st=$?"; done
for i in 1 2; do break | cat; echo "d$i"; done
for i in 1 2; do x=$(break; echo in); echo "e$i [$x]"; done
for i in 1 2; do echo x | { break; echo in; }; echo "f$i st=$?"; done
for i in 1 2; do (break 2; echo in); echo "g$i st=$?"; done
echo x | break; echo "h st=$?"
(break; echo in2); echo "i st=$?"
for i in 1; do f() { break; }; echo x | f; echo "j st=$?"; done
for i in 1 2; do (for j in 1 2; do break 2; done; echo in3); echo "k$i"; done
