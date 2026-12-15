# W7-31, W7-32: zparseopts optional arguments (::) and -A with +
zmodload zsh/zutil
for args in "-b value" "-b -c" "-bx y" "-b" "-c -b v w" "-cb v"; do set -- ${=args}; o=(); zparseopts -D -a o b:: c; print -r -- "[$args] ${(qq)o} | $#: $*"; done
set -- -v -v -w x -w y -b -b z; zparseopts -A h v+ w+: b::; print -r -- "<$h[-v]> <$h[-w]> <$h[-b]>"
set -- -v; zparseopts -A h2 v; print "<$h2[-v]>" ${(k)h2}
set -- -w x -w y; zparseopts -A h3 w:; print -rl -- "$h3[-w]"
set -- -v -v -v; zparseopts -a ar v+; print -rl -- $ar
