print -r -- (c|d).txt
print -r -- *.(txt|zz)
f=c.txt
[[ $f == (c|d).txt ]] && print alt-match
case $f in (*.txt) print case-paren ;; esac
case $f in *.(txt|md)) print case-alt ;; esac
