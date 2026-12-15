# subscripts are arithmetic, a ternary in an offset, extglob taken at match time,
# set +B and one-word brace expansions, ~+ ~- and tildes in assignment-like arguments, BASH_SUBSHELL in $( )
a[010]=x; e=([010]=q); g[010]+=s; echo "${!a[@]} ${!e[@]} ${!g[@]} ${a[8]} ${g[010]}"
unset "a[010]"; echo "${#a[@]}"; h[ 3 ]=t; echo "${!h[@]}"
x=abcdef; n=1; echo ${x:1>0?1:2:2} ${x:0?1:2} ${x:1:1?2:3} ${x:(1>0?3:1)} ${x: -2} ${x:n?n:0:n}
shopt -u extglob; s=ab; p='@(a)'; echo "trim:${s#$p} sub:${s/$p/X}"
[[ a == $p ]] && echo "cond: yes"; case a in $p) echo "case: yes";; *) echo "case: no";; esac
echo {a,b} x{1..2}; set +B; echo {a,b} x{1..2}; b=({p,q}); echo "${b[@]}"; set -B
echo {01..01} {a..a} x{5..5}y {a} {} a{b}c {1..3..0} {,} {a,} {x..y..} "{a,b}" {a,b
HOME=$PWD/test-home; cd /tmp; cd /; echo ~+ ~- ~-/x a=~+:~-
echo a=~:~ --x=~ b=~/q 1a=~ a[1]=~ "a"=~ a=x~ a+=~
set -o posix; echo a=~:~; set +o posix
echo $BASH_SUBSHELL $(echo $BASH_SUBSHELL) $( (echo $BASH_SUBSHELL) ) `echo $BASH_SUBSHELL` $(echo $(echo $BASH_SUBSHELL))
unset HOME; echo ~/x
# 06.10: a subscript reached through ${!p} or a nameref is expanded when used
declare -A h6=(["a b"]=1 [b]=2 ['$k']=lit); k=b
for p in 'h6["a b"]' 'h6[$(echo b)]' 'h6[$k]' 'h6[\$k]' "h6['\$k']" 'h6[a b]'; do echo "$p -> ${!p-unset}"; done
declare -n r6='h6[$k]'; k=x; echo "${r6-unset}"; r6=new; echo "${h6[x]}"
a6=(x y z); i=1; p='a6[$i]'; echo "${!p}"; declare -n s6='a6[$i+1]'; echo "$s6"
