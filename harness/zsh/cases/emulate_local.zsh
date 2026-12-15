# emulate -L zsh from a caller with options that are not the defaults: errexit, pipefail and noclobber
# are reset inside, LOCAL_TRAPS is on, and the caller's options come back
setopt errexit pipefail noclobber
f() { emulate -L zsh; false; [[ -o errexit ]] && print e; [[ -o pipefail ]] && print p; [[ -o clobber ]] && print c; [[ -o localtraps ]] && print lt; print survived; }
f
[[ -o errexit && -o pipefail && ! -o clobber ]] && print restored
unsetopt errexit
trap "print outer" USR1
g() { emulate -L zsh; trap "print inner" USR1; }
g
kill -USR1 $$
print done
