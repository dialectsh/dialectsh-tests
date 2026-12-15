# here-documents: backslash-newlines on standard input, EOF) inside $( ), quoted delimiters; $* joined by IFS
printf 'cat << EO\\\nF\nfoo\\\nbar\nEOF\ncat <<END\nhello\\\nEND\nEND\ncat <<END\nhi\nEND\\\nEND\nEND\necho end\n' | "$BASH"
"$BASH" -c 'a=$(cat <<EOF
this paren ) is a problem
EOF)
echo "[$a]"; c=$(echo $(cat <<EOF
z )
EOF))
echo "[$c]"' 2>&1 | sed 's/^[^:]*: line/line/'
x=b; cat <<"E$x"
h$x
E$x
cat <<E"x"y
w
Exy
cat <<'A"B'
v
A"B
# unquoted $* and ${a[*]} where nothing is split: joined with IFS's first character
(IFS=:; x=(a "b c"); y=${x[*]}; z=${x[@]}; echo "$y|$z"; set -- p q; y=$*; z=$@; echo "$y|$z"; cat <<< $*; cat <<< ${x[*]}; cat <<< $@
 case ${x[*]} in a:b*) echo m;; esac; [[ ${x[*]} == a:b* ]] && echo m2; y=${x[*]#a}; echo "$y"; unset IFS; y=$*; echo "$y"; IFS=; y=$*; echo "$y")
