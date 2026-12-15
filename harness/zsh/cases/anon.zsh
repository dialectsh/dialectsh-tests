() { print anon $# "$1" }
() { print args: "$@" } x y z
() {
  local v=inner
  print $v
}
print ${v-unset}
function { print fn-anon $1 } q
