setopt nullglob
print -r -- x *.zzz y
unsetopt nullglob
setopt nonomatch
print -r -- x *.zzz y
