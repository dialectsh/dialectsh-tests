x=$(print -l a b c)
print -r -- $x
print -r -- ${(f)"$(print -l q r)"}
lines=(${(f)"$(printf 'one two\nthree\n')"})
print -r -- $#lines "$lines[1]"
n=$(print -n)
print -r -- "[$n]"
