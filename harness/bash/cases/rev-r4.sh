f(){ local PATH=/usr/bin:/bin; sh -c 'echo "$PATH"'; }; f
export X=1; g(){ local X; declare -p X; X=3; sh -c 'echo X=$X'; }; g
declare q=(a b) x=arr1; declare -p x
h(){ local -a l=(1 2) m=arr1; declare -p m; }; h
readonly R=1; k(){ local R=2; echo "st=$? R=$R"; }; k
