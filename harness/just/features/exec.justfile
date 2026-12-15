set positional-arguments

default: lines

lines:
  echo one
  -false
  echo two

fail:
  echo before
  exit 3
  echo never

sb arg="x":
  #!/bin/sh
  echo "shebang $1 {{arg}}"
  echo "args: $#"

sbbash:
  #!/usr/bin/env bash
  set -euo pipefail
  arr=(a b c)
  echo "${arr[1]} ${#arr[@]}"

sbpy:
  #!/usr/bin/env python3
  print("py", 1 + 2)

sbmissing:
  #!/nonexistent/interp
  echo no

sbfail:
  #!/bin/sh
  echo partial
  exit 4

pos a b="dflt" +rest="r":
  echo "$0|$1|$2|$3|$#"

term:
  kill -TERM $$
  echo after

deps: (pos "x" "y") lines
  echo deps-body

both: lines && fail
  echo mid
