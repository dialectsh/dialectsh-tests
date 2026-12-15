# set -n, set +B, set -u with ${#a[i]} and x+=,
# getopts within a word after OPTIND or set --, leaving posix mode, local - and inherit_errexit, cd (-L falling
# back, cdable_vars, //, CDPATH), source (nested arguments, -p, directories, binary text and NUL bytes, caller,
# RETURN traps, bash_source_fullpath), LINENO in loops and RETURN traps, BASH_ALIASES, local BASH_ARGV0, aliases
# (reserved words, after f(), a blank-ended alias before quoted words, before a redirection), type -f, umask,
# an arithmetic comma list cut short, empty associative keys through printf -v and read
"$BASH" -c 'printf '"'"'%.2f/%g'"'"' 0.045 1e400
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=de_DE.utf8; printf "%'"'"'d %.2f" 1234567 1,25
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.utf8; printf '"'"'<%.*ls>/<%lc>/%S/%C'"'"' 1 éX é é é
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d,'"'"' 7 bad 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'\u00e9|%b'"'"' '"'"'\u00e9'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s array_expand_once; k=foo; declare -A a; printf -v '"'"'a[$k]'"'"' x; printf '"'"'%s'"'"' "${!a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d'"'"' "'"'"'é"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf -v '"'"'a[-1]'"'"' x; echo "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%.*s'"'"' -08 xyz
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%+x'"'"' 16
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%.0f'"'"' 0xffffffffffffffff
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.utf8; printf '"'"'%q/%Q'"'"' $'"'"'\342\200\250'"'"' $'"'"'\342\200\250'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r='"'"'a[1]'"'"'; printf -v '"'"'r[0]'"'"' x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%(%s)T'"'"' 123x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%b'"'"' '"'"'\u'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%g'"'"' 1e5000
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d%b'"'"' bad '"'"'\c'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf -v t '"'"'%(%s)T'"'"' -01; (( t > 0 ))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'x%nY%nZ'"'"' '"'"''"'"' '"'"'x-y'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d'"'"' -92233720368547758080
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%s\n%n'"'"' A a B b >&-; r=$?; echo "${a-unset}/${b-unset}"; exit "$r"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%u'"'"' 18446744073709551616x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%5(x)y'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%.Q|%.0Q'"'"' x x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%*n'"'"' -2147483648 n
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(aa bb); IFS=:; v=${a[@]//a/x}; w=${a[@]^^}; s=${a[@]: -2}; printf '"'"'<%s>'"'"' "$v" "$w" "$s"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; shopt -s nocasematch; x=Été; printf %s "${x//é/X}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=abc; p=; printf '"'"'<%s>'"'"' "${x^^$p}" "${x^^"$p"}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; a=([2]=x); printf %s "${a@a}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(ab CD); IFS=; u="${a[@]@u}"; l="${a[@]@L}"; k="${a[@]@k}"; printf '"'"'<%s>'"'"' "$u" "$l" "$k"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /usr/share; PROMPT_DIRTRIM=1; p='"'"'\w'"'"'; printf %s "${p@P}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -u extglob; x=abc; printf %s "${x^^@(a|b)}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r; printf '"'"'<%s>'"'"' "${!r}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(); p='"'"'a[1]'"'"'; printf %s "${!p:=x}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(ab cd); declare -n r='"'"'a[1]'"'"'; printf '"'"'<%s>'"'"' "${r@a}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(); set -- "${a[@]@K}"; printf %s "$#"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=_; p=(MY VAR); MY_VAR=value; printf %s "${!p[*]@U}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; printf '"'"'<%s>'"'"' "${h[@]@a}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(a b); i=0; declare -n r='"'"'a[i++]'"'"'; printf '"'"'<%s>'"'"' "${r@U}" "$i"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(a b); printf '"'"'<%s>'"'"' "${a[@]/a/$((a[1]=7))}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=abc; set -- "${x[@]: -4}"; printf %s "$#"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c ': & p=$!; printf %s "${!/#$p/ok}"; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'p='"'"'a[]'"'"'; a=(ok); printf %s "${!p}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h=([a:b]=2); s=abcd; printf %s "${s: -(h[a:b]):1}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=outer; f(){ local a=("$a" tail) b="${a[1]}"; declare -p a b; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=old; y=old; x=new export x; y=new readonly y; declare -p x y
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=global; declare -n r=x; f(){ local x=local; declare -g r=new; }; f; echo "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly s=A; declare -u s 2>/dev/null; echo "$?"; declare -p s
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare SHELLOPTS=changed 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x='"'"'bad name'"'"'; declare -n x 2>/dev/null; echo "$?"; declare -p x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=old; f(){ declare -g x=new; }; x=tmp f; echo "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=2; f(){ local x=9; declare -gi x=x+1; }; f; declare -p x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; x=$'"'"'\342\200\250'"'"'; a=("$x"); declare -A m=(["$x"]="$x"); declare -p x a m
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r; declare -a r; declare -p r
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -t n; typeset +t n; declare -p n
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'while false; do :; done; echo "$?/${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '! { false | true; }; echo "$?/${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly i; for i in a; do :; done 2>/dev/null || echo handled
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for ((i=0;i<1;i+=$(echo 1; exit 7))); do false; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in 1; do eval "break; echo child" 2>/dev/null & wait; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in "$(break; echo word)"; do echo "<$i>"; done 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in a; do v=${ echo value; break; }; done; echo "${v-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case 1 in
1) : ;;&
$LINENO) echo hit;;
esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(aa bb); IFS=:
for e in '"'"'${a[@]}'"'"' '"'"'${a[@]#a}'"'"' '"'"'${a[@]##a}'"'"' '"'"'${a[@]%b}'"'"' '"'"'${a[@]%%b}'"'"' '"'"'${a[@]/a/x}'"'"' '"'"'${a[@]//a/x}'"'"' '"'"'${a[@]/#a/x}'"'"' '"'"'${a[@]/%b/x}'"'"' '"'"'${a[@]^}'"'"' '"'"'${a[@]^^}'"'"' '"'"'${a[@],}'"'"' '"'"'${a[@],,}'"'"' '"'"'${a[@]~}'"'"' '"'"'${a[@]~~}'"'"' '"'"'${a[@]:0}'"'"' '"'"'${a[@]:0:2}'"'"' '"'"'${a[@]@Q}'"'"' '"'"'${a[@]@E}'"'"' '"'"'${a[@]@P}'"'"' '"'"'${a[@]@A}'"'"' '"'"'${a[@]@K}'"'"' '"'"'${a[@]@a}'"'"' '"'"'${a[@]@u}'"'"' '"'"'${a[@]@U}'"'"' '"'"'${a[@]@L}'"'"' '"'"'${a[@]@k}'"'"' '"'"'${a[@]-x}'"'"' '"'"'${a[@]:-x}'"'"' '"'"'${a[@]+x}'"'"' '"'"'${!a[@]}'"'"' '"'"'${@}'"'"' '"'"'${@#a}'"'"' '"'"'${@//a/x}'"'"' '"'"'${@^^}'"'"' '"'"'${@:1}'"'"' '"'"'${@@Q}'"'"' '"'"'${@@U}'"'"'; do
  set -- aa bb
  eval "v=$e; w=\"$e\""; printf '"'"'%s <%s><%s>\n'"'"' "$e" "$v" "$w"
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(aa bb); IFS=
for e in '"'"'${a[@]}'"'"' '"'"'${a[@]#a}'"'"' '"'"'${a[@]##a}'"'"' '"'"'${a[@]%b}'"'"' '"'"'${a[@]%%b}'"'"' '"'"'${a[@]/a/x}'"'"' '"'"'${a[@]//a/x}'"'"' '"'"'${a[@]/#a/x}'"'"' '"'"'${a[@]/%b/x}'"'"' '"'"'${a[@]^}'"'"' '"'"'${a[@]^^}'"'"' '"'"'${a[@],}'"'"' '"'"'${a[@],,}'"'"' '"'"'${a[@]~}'"'"' '"'"'${a[@]~~}'"'"' '"'"'${a[@]:0}'"'"' '"'"'${a[@]:0:2}'"'"' '"'"'${a[@]@Q}'"'"' '"'"'${a[@]@E}'"'"' '"'"'${a[@]@P}'"'"' '"'"'${a[@]@A}'"'"' '"'"'${a[@]@K}'"'"' '"'"'${a[@]@a}'"'"' '"'"'${a[@]@u}'"'"' '"'"'${a[@]@U}'"'"' '"'"'${a[@]@L}'"'"' '"'"'${a[@]@k}'"'"' '"'"'${a[@]-x}'"'"' '"'"'${a[@]:-x}'"'"' '"'"'${a[@]+x}'"'"' '"'"'${!a[@]}'"'"' '"'"'${@}'"'"' '"'"'${@#a}'"'"' '"'"'${@//a/x}'"'"' '"'"'${@^^}'"'"' '"'"'${@:1}'"'"' '"'"'${@@Q}'"'"' '"'"'${@@U}'"'"'; do
  set -- aa bb
  eval "v=$e; w=\"$e\""; printf '"'"'%s <%s><%s>\n'"'"' "$e" "$v" "$w"
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'while false; do :; done; echo "1 $?/${PIPESTATUS[*]}"
! { false | true; }; echo "2 $?/${PIPESTATUS[*]}"
{ false | true; }; echo "3 $?/${PIPESTATUS[*]}"
if false | true; then :; fi; echo "4 $?/${PIPESTATUS[*]}"
for i in a; do false | true; done; echo "5 $?/${PIPESTATUS[*]}"
for i in; do :; done; echo "6 $?/${PIPESTATUS[*]}"
(false | true); echo "7 $?/${PIPESTATUS[*]}"
false | true; ! :; echo "8 $?/${PIPESTATUS[*]}"
case x in x) false | true;; esac; echo "9 $?/${PIPESTATUS[*]}"
until true; do :; done; echo "10 $?/${PIPESTATUS[*]}"
f(){ false | true; }; f; echo "11 $?/${PIPESTATUS[*]}"
x=$(false); echo "12 $?/${PIPESTATUS[*]}"
[[ a == b ]]; echo "13 $?/${PIPESTATUS[*]}"
while false | true; do break; done; echo "14 $?/${PIPESTATUS[*]}"
if false; then :; fi; echo "15 $?/${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(); set -- "${a[@]@K}"; echo "K $#"; set -- "${a[@]@k}"; echo "k $#"; set -- "${a[@]@Q}"; echo "Q $#"; set -- "${a[@]@A}"; echo "A $#"; set -- "${a[@]@a}"; echo "a $#"
declare -A h; printf '"'"'<%s>'"'"' "${h[@]@a}" "${h[*]@a}" "${h@a}"; echo; declare -a e; printf '"'"'<%s>'"'"' "${e[@]@a}" "${e@a}"; echo
x=abc; set -- "${x[@]: -4}"; echo "s $#"; set -- "${x[@]:5}"; echo "s2 $#"; set -- "${x: -4}"; echo "s3 $#"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r; printf '"'"'<%s>'"'"' "${!r}"; echo " $?"
p='"'"'a[]'"'"'; a=(ok); printf '"'"'<%s>'"'"' "${!p}"; echo " $?"
a=(); p='"'"'a[1]'"'"'; printf '"'"'<%s>'"'"' "${!p:=x}"; echo " $? ${a[1]-unset}"
p='"'"'b[1]'"'"'; printf '"'"'<%s>'"'"' "${!p:=y}"; echo " $? ${b[1]-unset}"
: & q=$!; wait; printf "<%s>" "${!/#$q/ok}"; echo
x=abc; p=; printf '"'"'<%s>'"'"' "${x^^$p}" "${x^^"$p"}" "${x,,$p}" "${x^$p}" "${x/$p/z}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case 1 in
1) echo "a $LINENO" ;;&
$LINENO) echo hit;;
*) echo "b $LINENO";;
esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%.2f/%g\n'"'"' 0.045 1e400; printf '"'"'%g\n'"'"' 1e-5000; echo rc=$?; printf '"'"'%.3f\n'"'"' 0x1p3 "'"'"'A" -0 1.5e3x; echo rc=$?; printf '"'"'%.20g %.0f %10.3e|%-8g|\n'"'"' 0.1 0xffffffffffffffff 3.14159 2.5
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for fl in '"'"'+'"'"' '"'"' '"'"' '"'"'#'"'"' '"'"'0'"'"' "'"'"'" '"'"'-'"'"'; do for c in d i o u x X e f g c s; do printf -- "%${fl}5${c}|" 17; done; echo; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d\n'"'"' 7 bad 8 2>&1; printf '"'"'%d,'"'"' 7 bad 8 2>&1; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d\n'"'"' -92233720368547758080 9223372036854775808; printf '"'"'%u\n'"'"' 18446744073709551616x; printf '"'"'%d\n'"'"' 99999999999999999999x -08 08 0x 0xg 12a "" " 7"; printf '"'"'%.*s|\n'"'"' -08 xyz; printf '"'"'%(%s)T\n'"'"' 123x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%b|'"'"' '"'"'\u'"'"' '"'"'\U'"'"' '"'"'\x'"'"' '"'"'\ux'"'"'; echo " rc=$?"; printf '"'"'\u|\x|\n'"'"'; echo -e '"'"'\u|\x'"'"'; printf '"'"'é|%b\n'"'"' '"'"'é'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%d%b'"'"' bad '"'"'\c'"'"'; echo " rc=$?"; printf '"'"'%.Q|%.0Q|%.1Q|%.Q|%5.Q|%-4.Q|%.s|%.q|\n'"'"' x x abc '"'"'a b'"'"' ab ab xy xy
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'ab%nc|'"'"' '"'"'a[1]'"'"'; echo "rc=$?"; printf '"'"'ab%ncd|'"'"' '"'"''"'"'; echo "rc=$?"; printf '"'"'%s%n|'"'"' x 1x y; echo rc=$?; printf '"'"'%*n|'"'"' -2147483648 n; echo "rc=$? $n"; printf '"'"'%s\n'"'"' a b >&-; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf -v '"'"'a[-1]'"'"' x; echo "p $?"; read '"'"'a[-1]'"'"' <<< x; echo "r $?"; declare '"'"'a[-1]=x'"'"' b=2; echo "d $? $b"; f(){ local '"'"'a[-1]=x'"'"'; echo "l $?"; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r='"'"'a[1]'"'"'; printf -v '"'"'r[0]'"'"' x; echo rc=$?; read '"'"'r[0]'"'"' <<< x; echo rc=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s array_expand_once; k=foo; declare -A a; printf -v '"'"'a[$k]'"'"' x; read '"'"'a[$k]'"'"' '"'"'a[$k$k]'"'"' <<< '"'"'y z'"'"'; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=de_DE.utf8; printf "%.2f|%'"'"'d|%'"'"'.2f|%g\n" 1,25 1234567 1234567,5 0x1p1; printf '"'"'%.2f\n'"'"' 1.25; LC_ALL=C; printf '"'"'%.1f\n'"'"' 2.5
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; printf '"'"'%d %d\n'"'"' "'"'"'é" "'"'"'$(printf '"'"'\303'"'"')"; LC_ALL=C; printf '"'"'%d\n'"'"' "'"'"'é"; LC_ALL=C.utf8; printf '"'"'%q|'"'"' $'"'"'\342\200\250'"'"' $'"'"'\302\205'"'"' café; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=abc; p=; printf '"'"'<%s>'"'"' "${x^^$p}" "${x^^"$p"}" "${x^$p}" "${x^^""}" "${x^^${p}}"; shopt -u extglob; printf '"'"'<%s>'"'"' "${x^^@(a|b)}" "${x^^!(a)}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /usr/share/doc 2>/dev/null || cd /usr/share; for t in 0 1 2 3 x; do PROMPT_DIRTRIM=$t; p='"'"'\w|\W'"'"'; printf '"'"'<%s>'"'"' "${p@P}"; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for e in '"'"'${s: -(h[a:b]):1}'"'"' '"'"'${s:1:h[a:b]}'"'"' '"'"'${s:1>0?1:2:1}'"'"' '"'"'${s:(1?1:2):1}'"'"' '"'"'${s:(1):(2)}'"'"'; do declare -A h=([a:b]=2); s=abcd; eval "printf '"'"'<%s>'"'"' \"$e\""; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(a b); printf '"'"'<%s>'"'"' "${a[@]/a/$((a[1]=7))}"; a=(a b); printf '"'"'<%s>'"'"' "${a[@]#$((a[0]=9))}"; x=q; printf '"'"'<%s>'"'"' "${x/q/$((x=3))}" "${x#$((x=44))}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(ab cd); declare -n r='"'"'a[1]'"'"'; printf '"'"'<%s>'"'"' "${r@a}" "${r@U}" "${r@A}" "${r@K}"; i=0; declare -n s='"'"'a[i++]'"'"'; printf '"'"'<%s>'"'"' "${s@U}" "$i" "${s}" "$i"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=_; p=(MY VAR); MY_VAR=value; printf '"'"'<%s>'"'"' "${!p[*]@U}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s nocasematch; x=ABC; printf '"'"'<%s>'"'"' "${x//b/X}"; LC_ALL=C.UTF-8; x=Été; printf '"'"'<%s>'"'"' "${x//é/X}" "${x#é}" "${x//[é]/Z}" "${x/%É/E}"; [[ É == é ]] && echo -n M; shopt -u nocasematch; printf '"'"'<%s>'"'"' "${x//[é]/Z}" "${x/%?/2}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(); printf '"'"'<%s>'"'"' "${a[@]@A}"; a=(x y); printf '"'"'<%s>'"'"' "${a[@]@A}" "${a[*]@A}"; x=s; printf '"'"'<%s>'"'"' "${x[@]@A}"; declare -a d; printf '"'"'<%s>'"'"' "${d[@]@A}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=g; f(){ local x=1 a=(q) y=$x z=${a[0]}; echo "y=$y z=$z"; }; f; f2(){ local b=${a2[0]} a2=(q) c=${a2[0]}; declare -p a2; }; f2; declare -p a2; f4(){ local a4=(1 2) n=${#a4[@]} a4=(9) m=${#a4[@]}; echo "$n $m"; }; f4; declare -A m=([k]=v) z=${m[k]}; echo "z=$z"; declare -ai ia=(1+1) q=${ia[0]}; echo "q=$q"; a=outer; g(){ local a=("$a" tail) b="${a[1]}"; declare -p a b; }; g
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly r=(1)
declare -a r=(2); echo same
echo st=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=old; x=new export x; declare -p x; y=old; y=new readonly y; declare -p y; t=1; t=2 export t=3; declare -p t; n=1; n=2 export -n n; declare -p n
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=old; f(){ declare -g x=new; echo "in=$x"; }; x=tmp f; echo "$x"; z=1; h(){ z=2; }; z=0 h; echo $z
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly s=A; declare -u s; echo "$?"; declare -p s; declare SHELLOPTS=changed; echo "$?"; x='"'"'bad name'"'"'; declare -n x; echo "$?"; declare -p x; declare -t n; typeset +t n; declare -p n; declare -n r; declare -a r; declare -p r
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly i; for i in a; do echo body; done; echo "st=$?"; echo next
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for ((i=0;i<1;i+=$(echo 1; exit 7))); do false; done; echo $?; for ((i=0;i<2;i++)); do (exit $i); done; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in 1; do eval "break; echo e" & wait; echo a $?; done; for i in 1 2; do { echo in$i; continue; echo no; } & wait; echo w$i; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in "$(break; echo word)"; do echo "<$i>"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in a b; do v=${ echo value$i; break; }; echo inloop; done; echo "${v-unset}"; for i in a b; do echo "w=${ echo W$i; continue; }"; echo after; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
