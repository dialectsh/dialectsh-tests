# W7-21: source FILE ARGS gives the caller its positional parameters back, whatever set did in the file
print -r -- 'print -r -- in: $# $@; set -- c d e' > s.zsh
set -- a; source ./s.zsh b; print -r -- $# $1
. ./s.zsh x y; print -r -- $# $@
source ./s.zsh; print -r -- $# $@
