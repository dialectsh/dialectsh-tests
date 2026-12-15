x=hello
[[ $x == h* ]] && print glob
[[ $x = hello ]] && print eq
[[ $x != world ]] && print ne
[[ -n $x && -z $nope ]] && print nz
[[ $x =~ 'l+' ]] && print regex $MATCH
[[ abc123 =~ '([a-z]+)([0-9]+)' ]] && print $match[1] $match[2]
[[ 5 -gt 3 ]] && print num
[[ -d a && -f c.txt && -L l ]] && print files
[[ a < b ]] && print lt
