# function ${=names} { }: names from an expansion
W="
  aa
  bb
"
function ${=W} {
  print -r -- "$0:$*"
}
aa 1 2; bb x; print ${(ok)functions}
