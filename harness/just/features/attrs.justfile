alias b := build
alias t := test

# build it
[group('dev')]
build:
  echo build

[private]
hidden:
  echo hidden

[group('dev')]
[group("ci")]
test: build
  echo test

[confirm]
danger:
  echo boom

[confirm("Really?")]
danger2:
  echo boom2

[no-cd]
where:
  pwd

[doc('documented')]
docd:
  echo d

[no-exit-message]
quietfail:
  exit 3

[linux]
onlylinux:
  echo linux

_under:
  echo u
