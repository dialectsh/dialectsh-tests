emulate sh -c 'x="a b"; for w in $x; do print -r -- w=$w; done'
x="c d"; for w in $x; do print -r -- z=$w; done
emulate zsh -o shwordsplit -c 'for w in $x; do print -r -- s=$w; done'
print st=$?
