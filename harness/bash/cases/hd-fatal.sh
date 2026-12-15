# a fatal expansion error (unbound, ${x?}) in a here-document or here-string fails the command (1; 127 under -c);
# BASH_XTRACEFD checked when set (emptied or unset: its descriptor closed); a lone [ is no pattern (failglob,
# nullglob); set -t; a process substitution in a loop; \) \( \| in extglob groups; $? in a RETURN trap; a RETURN
# trap of the caller and . in an untraced function
SH=$BASH; D=${TMPDIR:-/tmp}/rt.$$; mkdir -p $D; cd $D
cat > hu.sh <<'XEOF'
set -u
cat <<EOF2
$unset_var
EOF2
echo "after $?"
cat <<< "$unset2"; echo "hs $?"
echo x > "$unset3"; echo "redir $?"
echo "$unset4"; echo "not here"
XEOF
"$SH" hu.sh 2>&1; echo "rc=$?"
cat > hq.sh <<'XEOF'
cat <<E
${u?boom}
E
echo "after $?"
cat <<< ${u2?b2}; echo "hs $?"
set -u
cat <<E
${u3}
E
echo "a3 $?"
XEOF
"$SH" hq.sh 2>&1; echo "rc=$?"
"$SH" -c "$(cat hq.sh)" 2>&1 | sed "s/^[^:]*: line/line/"
for t in 'shopt -s failglob; echo [abc; echo "$?"' 'shopt -s failglob; echo a[b; echo [; echo x[a-; echo "$?"' 'shopt -s failglob; echo [ab]c; echo "$?"' 'shopt -s nullglob; echo [abc a[b [] [!] "["x]; echo $?' 'shopt -s failglob; echo [[:alpha:]; echo $?' 'BASH_XTRACEFD=999; set -x; echo hi; set +x' 'BASH_XTRACEFD=bad; set -x; : a; set +x' 'BASH_XTRACEFD=; set -x; : b; set +x' 'BASH_XTRACEFD=" 2"; set -x; : c; set +x' 'BASH_XTRACEFD=-1; : d' 'exec 7>/dev/null; BASH_XTRACEFD=7; BASH_XTRACEFD=; echo hi >&7; echo $?' 'exec 7>/dev/null; BASH_XTRACEFD=7; unset BASH_XTRACEFD; echo hi >&7; echo $?' 'exec 7>/dev/null 8>/dev/null; BASH_XTRACEFD=7; BASH_XTRACEFD=8; echo hi >&7; echo $?' 'declare BASH_XTRACEFD=999; BASH_XTRACEFD+=1' 'exec 7>&1; BASH_XTRACEFD=7; set -x; : to7 2>/dev/null'; do echo "== $t"; "$SH" -c "$t" 2>&1 | sed 's/^[^:]*: line 1: //'; done
printf 'echo first\\necho second\\n' | "$SH" -t
cat > t2.sh <<'XEOF'
echo a; set -t; echo b
echo c
echo d
XEOF
"$SH" t2.sh
cat > t3.sh <<'XEOF'
set -t
if true; then echo x; fi; echo y
echo z
XEOF
"$SH" t3.sh
for i in 1; do cat <(break; echo "not read"); echo "after process substitution"; done
for i in 1 2; do cat <(continue; echo nr); echo "a$i"; done
for i in 1; do cat <(shift 1 2; echo in); echo "st $?"; done
shopt -s extglob
[[ \( == +(\() ]] && echo 1; [[ x == +(\() ]] && echo 2; [[ \) == +(\)) ]] && echo 3; [[ x == +(\)) ]] && echo 4
[[ '|' == @(\|) ]] && echo 5; [[ 'a)' == @(a\)) ]] && echo 6; [[ ')' == *(\)) ]] && echo 7; [[ 'x' == !(\)) ]] && echo 8
case ')' in +(\))) echo 9;; esac; v=')'; [[ $v == @(")") ]] && echo 10; [[ $v == @(\)|x) ]] && echo 11
shopt -u extglob
trap 'echo "[R ${FUNCNAME:-main} $?]"' RETURN
f() { false; return 3; }; f; echo "after f $?"
g() { true; return 4; }; g; echo "after g $?"
h() { false; }; h; echo "after h $?"
k() { return; }; false; k; echo "after k $?"
m() { (exit 7); return; }; m; echo "after m $?"
n() { trap 'echo "[n $?]"; (exit 9)' RETURN; return 5; }; n; echo "after n $?"
trap 'echo "[return: ${FUNCNAME:-main} -> $?]"' RETURN
level3() { echo "level3"; return 3; }
level2() { echo "level2"; level3; return 2; }
level1() { echo "level1"; level2; return 1; }
level1
echo "done $?"
printf 'false; return 3\\n' > src3.sh
trap 'echo "[R $?]"' RETURN; . ./src3.sh; echo "after $?"
f() { . ./src3.sh; echo "in f $?"; }; f
g() { trap 'echo "[G $?]"' RETURN; . ./src3.sh; echo "in g $?"; }; g
h() { . ./src3.sh; echo "in h $?"; }; declare -ft h; h
set -T; f; trap - RETURN
cd /; rm -rf $D
