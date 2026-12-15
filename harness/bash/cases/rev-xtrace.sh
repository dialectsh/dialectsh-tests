set -x
a="x y"; echo "$a" 'q' $a
f() { local v=1; return 0; }; f arg
[[ -n $a ]] && (( 1+1 ))
for i in 1; do :; done
x=$(echo sub)
arr=(1 "2 3")
case a in a) : ;; esac
y=1 z=2 env true
declare -A h=([k]=v)
for ((j=0;j<1;j++)); do :; done
[[ $a == x* && -z "" ]]
(( j += 2, j ))
b=$(echo $(echo deep))
export E=1
a+=more
s[2]=v
while false; do :; done
if [[ 1 -eq 1 ]]; then :; fi
let k=1
echo "$(( 1 + 2 ))"
set +x
