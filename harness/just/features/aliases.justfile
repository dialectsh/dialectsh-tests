alias a1 := build
alias a2 := build
alias _p := build
alias h := _hid
[private]
alias pv := build
# doc of a very long one
long aaaaaaaaaaaaaaaaaaaaa bbbbbbbbbbbbbbbbbbbb ccccccccccccc="x":
  echo l
alias l := long
build:
  echo b
_hid:
  echo h
# hidden doc
[doc("")]
nodoc:
  echo n
# real doc
[doc]
nodoc2:
  echo n
