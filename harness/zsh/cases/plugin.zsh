# what plugin files lean on: $0, functions[], modules[], options, is-at-least, source errors
print -r -- 'print -r -- src0=$0
0=renamed
print -r -- now=$0
f() { print -r -- f0=$0; }
f' > s.zsh
source ./s.zsh
print -r -- top=$0
functions[myf]='print -r -- in myf $1'
myf arg
print ${+functions[myf]} ${+functions[nosuch]}
[[ ${modules[zsh/nosuch]-} == loaded ]] || print no-module
[[ -o KSH_ARRAYS || -o SH_WORD_SPLIT ]] && print ksh-on
setopt extendedglob
[[ -o EXTENDED_GLOB ]] && print eg-on
[[ -o noextendedglob ]] || print eg-not-off
autoload -Uz is-at-least
is-at-least 4.3.11 && print new-enough
is-at-least 99 || print not-99
print -r -- 'a[0]=1
print not reached' > bad.zsh
source ./bad.zsh 2>/dev/null; print bad-st=$?
b[3]=z
print -r -- ${(t)b} $#b
