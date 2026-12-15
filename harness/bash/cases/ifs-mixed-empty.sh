# SPDX-License-Identifier: MIT
# W7-75: retain the delimiters around empty $@/$* elements, including IFS whitespace.
show() { printf '%s:' "$#"; printf '<%s>' "$@"; printf '\n'; }
for IFS in ' :' ': ' ' 	:' ''; do
  for a in '' ' ' ':' '::' 'a' 'a '; do
    for b in '' ' ' ':' ': '; do
      for c in '' ':' ':b' 'b'; do
        set -- "$a" "$b" "$c"
        show $@
        show $*
        show pre$@post
        show "$a"$@"$c"
      done
    done
  done
done
# preserve Bash's leading-delimiter behavior with non-white IFS.
IFS=:; set -- a :b; show $@; show $*
set -- a '' b; show $@
# The same shared splitting path for indexed arrays.
a=(':' '' ':b')
IFS=' :'; show ${a[@]}; show pre${a[@]}post
