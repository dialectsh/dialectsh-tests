IFS=: read -r a b c <<< "x:y:z:w"; echo "$a|$b|$c"
read -r -a arr <<< "  1 2   3 "; echo "${#arr[@]} ${arr[2]}"
printf 'a\0b\0' | { while IFS= read -r -d '' x; do echo "got $x"; done; }
while read -r l; do echo "[$l]"; done <<EOT
one
  two
EOT
cat <<-X
	tabbed $HOME_NOT
	X
x=$(cat <<'E'
literal $x
E
); echo "$x"
