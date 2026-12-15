# here-documents: $* split and joined as unquoted (IFS unset: as they are); $'' in a ${ } word is text
set -- 'p  q' r '*'
cat <<EOF
[$*] [$@] [${*}] [${u:-$*}]
[$'a\tb'] [${u:-$'a\tb'}] [${u:-a$'\x41'b}]
EOF
IFS=:
cat <<EOF
[$*] [${u:-$*}]
EOF
IFS=
cat <<EOF
[$*]
EOF
unset IFS
cat <<EOF
[$*]
EOF
# with $@ in the same document, $* is joined differently
set -- 'p  q' r; cat <<E
[$*]
E
cat <<E
[$*] [$@]
E
IFS=:; cat <<E
[$*] [$@]
E
IFS=; cat <<E
[$*] [$@]
E
cat <<E
[$*]
E
unset IFS; cat <<E
[$*] [$@]
E
