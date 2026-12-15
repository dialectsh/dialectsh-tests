setopt extendedglob
print -r -- ^c.txt
print -r -- *.txt~c.txt 2>/dev/null || print refused
