f() {
  local -a help verbose file
  zparseopts -D -E -- h=help -help=help v+=verbose f:=file
  print -r -- "help=$help verbose=$verbose file=$file rest=$*"
}
f -h -v -v -f out.txt a b
f --help x
f a -v b
g() {
  local -A opts
  zparseopts -D -A opts -- a b: c
  print -r -- ${(okv)opts} "|" $*
}
g -a -b val -c rest
