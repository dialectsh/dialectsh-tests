p='a*'
[[ abc == $p ]] && print literal-match || print no-literal
[[ abc == ${~p} ]] && print glob-match
case abc in $p) print case-lit ;; *) print case-other ;; esac
x='*'
print -r -- $x
