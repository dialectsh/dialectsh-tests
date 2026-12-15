x=1
print -r -- $+x $+nope ${+x} ${+nope}
a=(1 2)
print -r -- $+a $+a[2] $+a[5]
(( $+commands[sh] )) && print have sh
(( $+commands[no-such-cmd-zz] )) || print no cmd
f() { :; }
(( $+functions[f] )) && print have f
(( $+functions[g] )) || print no g
(( $+builtins[print] )) && print have print
