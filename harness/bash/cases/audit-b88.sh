# a+=( ) after writes, unset and mapfile -O (the highest
# index is remembered); comma expressions; patterns that are plain text in ${x#p} ${x%p} ${x/p/r}; ${x^^} ${x,,}

"$BASH" -c 'a=(x); a+=(y z); a[7]=q; a+=(r); declare -p a; unset "a[8]"; a+=(s); declare -p a; unset "a[8]" "a[7]"; a+=(t); declare -p a
a=(); a+=(x); a[-1]=y; a+=([5]=p q); a+=(r); declare -p a; mapfile -O 20 -t a < <(printf "m\n"); a+=(n); declare -p a
a=(1 2 3); unset a; a+=(x); declare -p a; b=(1); b=(); b+=(z); declare -p b
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -ai a=(1); a+=(a[0]+5 "a[1]*2"); a[10]=3; a+=(1); declare -p a
a=(x y); read -ra a <<< "p q"; a+=(r); declare -p a; a=(x); a[3]=w; a+=(v); declare -p a
a=(x y z); unset "a[2]"; a+=(w); declare -p a; unset "a[1]" "a[2]"; a+=(v); declare -p a
f() { local -a l=(1); l+=(2); l[5]=3; l+=(4); declare -p l; }; f; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=0; (( s += i % 7, i++ )); (( s += i % 7, i++ )); echo $s $i; (( x = 1, y = 2 )); echo $x $y; ((a=,b)); echo $?
for ((i = 0, j = 5; i < 3; i++, j--)); do echo -n "$i$j "; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=item-12-item; echo ${x#item-} ${x##item-} ${x%-item} ${x%%-item} ${x#zz} ${x%zz} ${x#} ${x%} ${x#"item-"} ${x#item\-} ${x/item/I} ${x//item/I} ${x//-} ${x/-} ${x//zz/q} ${x//\i/j}
x=a.b.c; echo ${x//./_} "${x//./&&}" ${x//"."/\&} "${x/b/[&]}"; shopt -u patsub_replacement; echo "${x//./&}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x="a b  c"; echo "${x// /_}" "${x//  /=}" "${x/ /}"; y="ébé"; echo ${y//b/x} ${y#é} ${y%é} ${y//é/e}
shopt -s nocasematch; x=ABab; echo ${x//a/x} ${x#a}; shopt -u nocasematch; shopt -s extglob; echo ${x//@(a)/y} ${x//+/z}
x="a\\b"; echo "${x//\\/|}" ${x#a\\} "${x%\\b}"; y="a*b"; echo "${y//\*/x}" "${y//"*"/y}" ${y#a\*}
a=(xa ya za); echo ${a[@]//a/A} ${a[@]#x} "${a[*]%a}"; set -- pa qa; echo ${@/a/b} ${*%a}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=hello; echo ${x^^} ${x,,} ${x^} ${x^^l} ${x,,L} ${x~~}; y=HeLLo; echo ${y^^} ${y,,}; z=éa; echo ${z^^}; a=(ab Cd); echo ${a[@]^^} ${a[@],,}
LC_ALL=tr_TR.UTF-8; x=istanbul; echo ${x^^}; LC_ALL=C.UTF-8; echo ${x^^}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(printf "%02000d" 0); y=${x#0}; z=${x%0}; w=${x//00/1}; echo ${#y} ${#z} ${#w}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in 1 2 3; do bash -c '"'"'echo "$HOSTNAME" "${#GROUPS[@]}"'"'"'; done | sort -u | wc -l
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
