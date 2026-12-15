# The compile cache (rt/ccache): a file sourced or run again behaves as the first time. LINENO, FUNCNAME,
# BASH_SOURCE and error lines; an alias and extglob set mid-file; one set mid-file only sometimes (a kept unit is
# used only under the options it was parsed with); a late syntax error; here-documents; an edited file; set -v,
# set -x and set -n
"$BASH" -c 'd=$(mktemp -d) || exit
cat > "$d/lib.sh" <<'"'"'EOF'"'"'
echo "top $LINENO ${BASH_SOURCE[0]##*/} ${FUNCNAME[0]-none}"
f() { echo "f $LINENO ${FUNCNAME[*]} ${BASH_LINENO[*]}"; }
f
nosuchcmd_b93
echo "end $LINENO"
[[ -n $EARLY ]] && return 4
echo "past return $LINENO"
EOF
for i in 1 2; do . "$d/lib.sh" 2>&1 | sed "s|$d/||; s/: line \([0-9]*\):/ L\1/"; done
EARLY=1; . "$d/lib.sh" >/dev/null 2>&1; echo "rc=$?"; unset EARLY; . "$d/lib.sh" 2>/dev/null | tail -1
"$BASH" -c ". '"'"'$d/lib.sh'"'"'" 2>&1 | sed "s|$d/||; s/: line \([0-9]*\):/ L\1/"
"$BASH" -c ". '"'"'$d/lib.sh'"'"'" 2>&1 | sed "s|$d/||; s/: line \([0-9]*\):/ L\1/"
rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'd=$(mktemp -d) || exit
cat > "$d/m.sh" <<'"'"'EOF'"'"'
shopt -s expand_aliases
alias hi='"'"'echo hi-alias'"'"'
hi $LINENO
shopt -s extglob
case foo.c in @(*.c|*.h)) echo "ext $LINENO" ;; esac
cat <<END
doc $LINENO ${v-unset}
  tab	kept
END
shopt -u extglob
unalias hi
EOF
for i in 1 2; do . "$d/m.sh"; done
shopt -s extglob; v=set; . "$d/m.sh"; shopt -u extglob; . "$d/m.sh"
alias hi='"'"'echo before'"'"'; . "$d/m.sh"
rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'd=$(mktemp -d) || exit
printf '"'"'%s\n'"'"' '"'"'echo "u1 $LINENO"'"'"' '"'"'[[ -n $X ]] && shopt -s extglob'"'"' '"'"'echo "u3 $LINENO"'"'"' '"'"'case foo in @(foo|bar)) echo "ext $LINENO" ;; esac'"'"' '"'"'echo "u5 $LINENO"'"'"' > "$d/m.sh"
for X in "" 1 "" 1 1; do ( . "$d/m.sh" ) 2>&1 | sed "s|$d/||; s/: line \([0-9]*\):/ L\1/"; done
printf '"'"'%s\n'"'"' '"'"'[[ -n $X ]] && alias q="echo Qalias"'"'"' '"'"'q 2>/dev/null || echo "no q $LINENO"'"'"' > "$d/a.sh"
shopt -s expand_aliases
for X in "" 1 "" 1; do ( . "$d/a.sh" ); done
rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'd=$(mktemp -d) || exit
printf '"'"'echo s1 $LINENO\necho s2\nif then\necho never\n'"'"' > "$d/syn.sh"
for i in 1 2; do . "$d/syn.sh" 2>&1 | sed "s|$d/||; s/: line \([0-9]*\):/ L\1/"; echo "rc=${PIPESTATUS[0]}"; done
printf '"'"'echo q1 $LINENO\necho "unended\n'"'"' > "$d/q.sh"
for i in 1 2; do . "$d/q.sh" 2>&1 | sed "s|$d/||; s/: line \([0-9]*\):/ L\1/"; echo "rc=${PIPESTATUS[0]}"; done
printf '"'"'echo one $LINENO\n'"'"' > "$d/ed.sh"; . "$d/ed.sh"
printf '"'"'echo two $LINENO\n\necho three $LINENO\n'"'"' > "$d/ed.sh"; . "$d/ed.sh"
printf '"'"'echo one $LINENO\n'"'"' > "$d/ed.sh"; . "$d/ed.sh"
printf '"'"'echo edited $LINENO\n'"'"' > "$d/ed.sh"; "$BASH" "$d/ed.sh"
rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'd=$(mktemp -d) || exit
printf '"'"'echo v1\ny=2 # c\nfor i in a; do echo "$i"; done\n'"'"' > "$d/v.sh"
for i in 1 2; do set -v; . "$d/v.sh"; set +v; done 2>&1
for i in 1 2; do set -x; . "$d/v.sh"; set +x; done 2>&1 | sed "s|$d/||"
for i in 1 2; do ( set -n; . "$d/v.sh"; echo no ); echo "n=$?"; done
rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'd=$(mktemp -d) || exit
printf '"'"'echo "main $LINENO ${BASH_SOURCE[0]##*/}"\nfalse\necho "st $?"\nnosuch_b93\ng() { return 5; }\ng; echo "g $?"\n(( 1 +\n'"'"' > "$d/s.sh"
for i in 1 2 3; do "$BASH" "$d/s.sh" 2>&1 | sed "s|$d/||g; s/: line \([0-9]*\):/ L\1/"; echo "rc=${PIPESTATUS[0]}"; done
rm -rf "$d"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
