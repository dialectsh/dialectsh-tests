# read takes a whole line at once (vp.readdelim: blocks from a regular file with the offset put back after the
# delimiter, bytes from a pipe), IFS splits by a pattern of its bytes, array counts are kept per table, and x+=text
# keeps its pieces until the value is read (lib/pure/vbuf.lua): the results are bash's
printf 'a b  c\nd\\ e f\\\ng h\n  lead trail  \nx\\\\y\nlast' > f1
printf 'one\0two\nthree\\\0four\n' > f2
printf 'p:q:r\n:s:\nt\n' > f3
show() { printf '<%s>' "$@"; echo; }
while read -r a b c; do show "$a" "$b" "$c"; done < f1; echo "st=$?"
while read a b c; do show "$a" "$b" "$c"; done < f1
while IFS= read -r l; do show "$l"; done < f1
while IFS= read l; do show "$l"; done < f1
while read -r l; do show "$l"; done < f2
while read l; do show "$l"; done < f2
while IFS=: read -r a b c; do show "$a" "$b" "$c"; done < f3
while IFS=: read -ra arr; do show "${#arr[@]}" "${arr[@]}"; done < f3
while read -d: -r x; do show "$x"; done < f3; show "last=$x"
read -d '' -r all < f2; show "$all"
# the offset after the line, for the next reader of the same descriptor
{ read -r first; cat; } < f1 | od -c | head -3
{ read -r first; read -r second; echo "[$first][$second]"; head -c 5; echo; } < f1
printf 'l1\nl2\nl3\n' | { read -r a; cat; }
cat f1 | while read -r a; do show "$a"; done
exec 3< f1; read -u 3 a; read -u 3 b; show "$a" "$b"; cat <&3; exec 3<&-
read -r x <<< "here string"; show "$x"
read -r x y <<EOF
heredoc line \\ two
EOF
show "$x" "$y"
read x < /dev/null; echo "st=$? x=[$x]"
printf 'noeol' | { read -r x; echo "st=$? [$x]"; }
printf 'back\\' | { read x; echo "st=$? [$x]"; }
printf 'a\\\nb\nc\n' > f4; read x < f4; show "$x"; { read x; read y; show "$x" "$y"; } < f4
printf '%s\n' 'one two three four' > f5; read a b < f5; show "$a" "$b"
IFS=' ' read -r a b <<< '  x   y   z  '; show "$a" "$b"
read -d '\' -r q <<< 'ab\cd'; show "$q"
read -d '\' q <<< 'ab\\cd\ef'; show "$q"
rm -f f1 f2 f3 f4 f5
for ifs in ' ' ':' ' :' ': ' $' \t\n' ',;' 'a' '' $'\r' $' \r' '.*' '%' '[]'; do
  for line in 'a b c' '  a  b  c  ' 'a:b:c' ':a::b:' ' : a : b : ' 'x,y;z,' 'a\ b c' 'a\:b:c' 'banana' $'p\rq\r' 'p.q*r' '50%x%' '[a]b' 'a:b:' 'a:b: ' ' a b '; do
    IFS=$ifs read -r a b <<< "$line"; show "r2 [$ifs]" "$line" "$a" "$b"
    IFS=$ifs read a b c <<< "$line"; show "e3 [$ifs]" "$line" "$a" "$b" "$c"
    IFS=$ifs read -ra arr <<< "$line"; show "ra [$ifs]" "$line" "${arr[@]}"
    IFS=$ifs read x <<< "$line"; show "e1 [$ifs]" "$line" "$x"
  done
done
# counts and the hash order of an associative array through growth and unsets
declare -A m
for ((i=0;i<20000;i++)); do m[x$i]=$i; if ((i % 7 == 3)); then unset "m[x$((i/2))]"; fi; done
echo "${#m[@]}"; echo "${!m[@]}" | cksum
m=([a]=1 [b]=2); echo "${#m[@]} ${!m[@]}"; m+=([c]=3 [a]=9); echo "${#m[@]} ${!m[@]} ${m[a]}"
unset 'm[zz]'; echo "${#m[@]}"; unset 'm[a]'; unset 'm[a]'; echo "${#m[@]}"
f() { local -A L=([p]=1); L[q]=2; echo "L ${#L[@]}"; }; f
a=(); for ((i=0;i<100;i++)); do a[${#a[@]}]=$i; done; echo "${#a[@]} ${a[99]}"
a+=(x y); echo "${#a[@]}"; unset 'a[0]' 'a[5]' 'a[500]'; echo "${#a[@]}"; a[5]=back; echo "${#a[@]}"; a[5]=again; echo "${#a[@]}"
unset 'a[-1]'; echo "${#a[@]}"; a=(1 2 3); echo "${#a[@]}"; a[0]+=z; echo "${#a[@]} ${a[0]}"
s=scalar; s[3]=t; echo "${#s[@]}"; s=new; echo "${#s[@]} ${s[@]}"
mapfile -t mf < <(printf '%s\n' l1 l2 l3); echo "${#mf[@]}"; mapfile -t -O 3 mf < <(printf '%s\n' l4 l5); echo "${#mf[@]}"
read -ra ra <<< "one two three"; echo "${#ra[@]}"; read -ra ra <<< "x"; echo "${#ra[@]}"
declare -a d=(1 2); d[7]=x; echo "${#d[@]}"; unset d; d[2]=y; echo "${#d[@]}"
[[ abc =~ (a)(b) ]]; echo "${#BASH_REMATCH[@]}"
declare -i ia=(1 2); ia+=(3); ia[1]+=5; echo "${#ia[@]} ${ia[@]}"
b=(x y z); ( b+=(w); echo "sub ${#b[@]}" ); echo "${#b[@]}"
c=(1 2 3); c=("${c[@]:1}"); echo "${#c[@]}"; declare -A e; e[k]=v; declare -a e2=(); echo "${#e[@]} ${#e2[@]}"
# x+=text: the value read whole wherever it goes (a subshell, a job, a coprocess, the environment)
s=; for ((i=0;i<3000;i++)); do s+=ab; done; echo "${#s}"; s+=$'\n'; t=$s; s+=end; echo "${#s} ${#t}"
s+=q; (echo "sub ${#s}"); s+=r; echo "$(echo ${#s})"; { echo "bg ${#s}"; } & wait
s+=z; coproc { echo "co ${#s}"; }; read -u ${COPROC[0]} l; echo "$l"; wait
s+=w; cat <(echo "ps ${#s}"); s+=v; echo "pipe ${#s}" | cat
declare -l lw=AB; lw+=CD; echo "$lw"; declare -i n=5; n+=3; echo "$n"; ro=x; readonly ro; (ro+=y) 2>/dev/null; echo "ro $?"
long=; for ((i=0;i<2000;i++)); do long+=x; done; declare -u up=$long; up+=y; echo "${up: -3}"
g() { local s; s=$1; for ((i=0;i<1500;i++)); do s+="$i,"; done; echo "${#s}"; }; g pre; echo "${#s}"
export ex=; for ((i=0;i<1200;i++)); do ex+=e; done; printenv ex | wc -c
arr2=(); for ((i=0;i<1100;i++)); do arr2[0]+=q; done; echo "${#arr2[0]}"
q=; for ((i=0;i<1100;i++)); do q+=z; done; q=(${q:0:3} b); echo "${q[@]}"
