# ${v////-} takes the / as the pattern,
# a bare $@ or ${a[@]} in a double-quoted pattern is text, extglob groups with a lone ( or [ inside; declare -f
# keeps (( )) as written, drops default descriptors, lays out <( ) bodies, `function a=b`; PIPESTATUS kept by a
# function definition, FUNCNEST as an integer only and taken back to the top; quoted ] and } in a regex,
# BASH_REMATCH declared under set -u; times and TIMEFORMAT formats with the locale's decimal point; ulimit numbers
"$BASH" -c 'v=a/b/c; printf "<%s>" "${v////-}" "${v///-}" "${v//\//-}" "${v/#//-}" "${v/%//-}" "${v////}" "${v/////}" "${v///}" "${v//}" "${v//#/-}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v=/a/; printf "<%s>" "${v/#//X}" "${v/%//X}" "${v/#/X}" "${v////}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- '"'"'?'"'"'; a=('"'"'?'"'"'); v=xy; printf '"'"'<%s>'"'"' ${v//$@/X} ${v#$@} ${v#$*} "${v#$*}" "${v#${@:1}}" "${v#${@}}" "${v/$@/X}" "${v%$@}" "${v##${a[@]}}" "${v##${a[*]}}" "${v##${a}}" "${v#${a[@]:0}}"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob
v=x; printf "<%s>" "${v##@("["|x)}" "${v##@(\[|x)}"; [[ x == @(\[|x) ]] && echo m1; case x in @(\[|x)) echo m2;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob
v=c; printf "<%s>" "${v##@(a(b)|c)}"; [[ c == @(a(b)|c) ]] && echo m1; [[ "a(b)" == @(a\(b\)|c) ]] && echo m2; [[ ab == @(a(b)|c) ]] && echo m3; [[ "x" == @(!(a)|q) ]] && echo m6; [[ "a" == +(a|*(b)) ]] && echo m7
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ : $(echo   x) "<(echo   y)" <(echo   y)a `echo   z` x<(echo  q) >(cat  -u; echo 2); ((i++)); (( j = 2 )); ((k=1,  m)); : 1>/dev/null 0<x 2>y 1>>z 1>|q 1<w 0>e; cat < <(echo   a); }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'function a=b { :; }; function x= { :; }; function x.y { :; }; declare -f | grep "()"; type a=b; f(){ function a=c { :; }; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; f(){ :; }; echo "$? ${PIPESTATUS[*]}"; (exit 2)|true; g(){ :; }; echo "${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'FUNCNEST=1
f(){ f; }
f
echo resumed:$?
f; echo same-line
echo next
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'FUNCNEST=1e0; f(){ g; }; g(){ echo ok; }; f; FUNCNEST=x; f; FUNCNEST=-1; f; FUNCNEST=" 1"; f; echo not reached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'FUNCNEST=1; f(){ f; }; (f; echo sub); echo $?; x=$(f; echo in); echo "[$x] $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; [[ a =~ '"'"'[ok]'"'"' ]]; [[ a =~ '"'"'.*+?(x){1}|^$'"'"' ]]; p='"'"'\]'"'"'; [[ '"'"']'"'"' =~ $p ]]; [[ aa =~ ^a{2"}"$ ]]; [[ '"'"']}'"'"' =~ ^'"'"']}'"'"'$ ]]; [[ '"'"'x]'"'"' =~ [x'"'"']'"'"'] ]]; echo $?; [[ '"'"'a'"'"' =~ [x'"'"']'"'"'] ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -a BASH_REMATCH; set -u; [[ x =~ x ]]; echo "${#BASH_REMATCH[@]}"; declare -p BASH_REMATCH
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'times | sed "s/[1-9]/0/g"; LC_ALL=de_DE.UTF-8; times | sed "s/[1-9]/0/g"; TIMEFORMAT="%3R %lU %0S %%"; time :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'ulimit -n 01x; ulimit -n 0X10; ulimit -n 0x; ulimit -n 08; ulimit -n 0z; ulimit -n 1.5;  ulimit -n " 9"; ulimit -n 0x20
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'ulimit -n 64; ulimit -Sn unlimited && ulimit -Sn; ulimit -Sn 100; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"

"$BASH" -c 'for f in '"'"'%1P'"'"' '"'"'%lP'"'"' '"'"'%4R'"'"' '"'"'%9R'"'"' '"'"'x%1Py%R'"'"' '"'"'%Q'"'"' '"'"'a%'"'"' '"'"'%7lR'"'"' '"'"'%%x'"'"'; do TIMEFORMAT=$f; { time :; } 2>&1 | sed '"'"'s/[1-9]/0/g'"'"'; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
