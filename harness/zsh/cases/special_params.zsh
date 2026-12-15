print -r -- ${#argv}
set -- one two three
print -r -- $argv[2] ${argv[-1]} $#
shift
print -r -- $@
print -r -- "$*"
print -r -- ${@[1]}
IFS=:
print -r -- "$*"
