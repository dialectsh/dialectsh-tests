f(){ local -n v=$1; v[k]=1; echo "${#v[@]} ${!v[@]}"; }; declare -A H; f H; declare -p H
for i in 1 2; do declare -n R=V$i; R=val$i; done; echo "$V1 $V2"
declare -n S1=T1; T1=(a b); echo "${S1[@]} ${#S1}"; S1=( c ); declare -p T1
g(){ declare -n x=$1; echo "${x:-def} ${x/a/b}"; }; T2=abc; g T2; g T9
export -n 2>/dev/null; declare -n E=EV; export E; E=ex; sh -c 'echo EV=$EV'
declare -n A1=arr; arr=(1 2 3); unset 'A1[1]'; echo "${arr[*]}"
declare -n RO=rov; readonly rov=1; RO=2; echo "st=$? rov=$rov"
