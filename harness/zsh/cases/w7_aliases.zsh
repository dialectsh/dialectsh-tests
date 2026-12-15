# W7-29: an alias defined in a script applies from the next line; unsetopt aliases
alias hi='print hello'
hi
hi there
f() { hi in f; }
f
unsetopt aliases
alias ho='print ho'
ho 2>/dev/null || print no-alias $?
setopt aliases
ho
