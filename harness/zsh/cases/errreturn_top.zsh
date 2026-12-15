# ERR_RETURN: a failure returns from a function; at the top of the script it ends the script
setopt err_return
f() { false; print not-reached }
if f; then print no; else print f=$?; fi
false || print guarded; ! true; print negated
g() { return 3 }; g
print not-reached either
