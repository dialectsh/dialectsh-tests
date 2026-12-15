x=/usr/local/bin/tool.sh
print -r -- ${${x##*/}%.sh}
print -r -- ${#${x//\//}}
a=(one two three)
print -r -- ${${a[2]}[1]}
print -r -- ${(U)${a[1]}}
print -r -- ${${(s:/:)x}[2]}
print -r -- ${${:-default}}
print -r -- ${#}
set -- a b c
print -r -- ${#} $# $#argv $argv[2]
