# an indexed array's subscript is the text of $(( )): single quotes and backslashes stay (an arithmetic error),
# double quotes go; an associative array's key is the expanded word. A backslash in $(( )) quotes only $ ` " \.
# (( )) over several lines is at the line it ends on (errors, LINENO, the DEBUG trap)
for t in "a=(); a['1']=x; echo st=\$? \${a[@]}" "a=(1 2); echo \${a['1']}" "declare -A h; h['k']=v; echo \${h['k']} \${!h[@]}" \
  "a=(['1']=x); echo \${a[@]}" 'a["1"]=x; echo $? ${a[@]}' "a=(1 2); echo \${a[\\'1\\']}" "a=(1 2); echo \"\${a['1']}\"" \
  "a=(1 2); unset a['1']; echo \$?" "a=(1 2); [[ -v a['1'] ]]; echo \$?" "a=(1 2); echo \${#a['1']}" "a=(1 2); a['1']+=x" \
  "declare -A h; h['k']=v; h[\\'q]=w; echo \${!h[@]}" "a=(1 2); a[1]=y; a[\"0\"]=z; echo \${a[@]}" "declare -i a; a['1']=3" \
  "a=(1 2); echo \${a['1']:-d}" "echo \$((\\'1\\'))" "echo \$((\\1))" 'echo $((\"1\"))' \
  $'((\n x=LINENO\n))\necho $x' $'trap \'echo T$LINENO\' DEBUG\n((\n1\n))' $'((1 +\n2 +\n)); echo st=$?' $'echo a\n(( x =\n 3 + ))\necho b'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line \([0-9]*\): /\1: /'
done
