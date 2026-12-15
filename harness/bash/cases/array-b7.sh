# declare -g name[i]=v under a local: the element to the local, the global made an array; compound assignment: an index
# before the first or past the last fails the script; a plain element: tilde only at its start; declare -A x[k];
# integer n+=v before a command; a prefix assignment and attributes through name references (one naming an element)
export HOME=/hh
declare -A g=([x]=1); h=5
f() { local -a g=(9); declare -g g[y]=2; declare -p g; local h=1; declare -g h[1]=7; declare -p h; declare -g k[2]=3; declare -p k; local -A m=([a]=1); declare -g m[b]=2; declare -p m; }
f; declare -p g h k m 2>&1
f2() { local s=1; declare -g s=2; echo "s=$s"; declare -g s+=3; echo "s=$s"; }; f2; echo "global s=$s"
(a=([-1]=x); declare -p a); echo "rc=$?"
(a=(p [-1]=x); declare -p a); echo "rc=$?"
(a=([0]=keep [18446744073709551615]=x y); declare -p a)
(a=([9223372036854775807]=x y); declare -p a); echo "rc=$?"
(a=(1 2); a+=([-1]=z); declare -p a); echo "rc=$?"
(declare -a a=([-1]=x); echo "st=$?"; declare -p a); echo "rc=$?"
(a=([-1]=x); echo after); echo "rc=$?"
f() { a=([-1]=x); echo "in f $?"; }; (f; echo "after f $?")
arr=(~ ~/bin) arr2=(~:~/bin /usr/bin:~ x=~ x=~:~); printf '<%s>' "${arr[@]}" "${arr2[@]}"; echo
declare -a d=(~:~ x=~:~); printf '<%s>' "${d[@]}"; echo
declare -A A=([k]=~:~); printf '<%s>' "${A[@]}"; echo
a3=([1]=~:~); printf '<%s>' "${a3[@]}"; echo
declare -i N=5; N+=3 env | grep ^N=; declare -i M=5; M+=3 eval 'echo $M'
declare -A no["key"]; declare -p no
target=old; declare -n ref=target
ref=new printenv target; echo "after: $target ref=$ref"
ref=n2 eval 'echo "in: $target $ref"'; echo "after: $target"
f() { echo "f: $target"; }; ref=n3 f; echo "after: $target"
arr=(a b c); declare -n r2='arr[2]'; declare -x r2; declare -p arr
declare -n r3='arr[1]'; r3=zz env | grep -c zz; declare -p arr
for o in -x -r -i -u; do "$BASH" -c "arr=(a b c); declare -n r='arr[2]'; declare $o r; echo \$?; declare -p arr r; r=Zq; declare -p arr" 2>&1 | sed "s,^[^:]*: line,line,"; done
