# local -I and a {var} redirection copy the variable: a long value built by += (kept as pieces) and an
# associative array's key index are copied too (a key added later to the outer one is listed)
buf="hdr:"; for ((i=0; i<200; i++)); do buf+="0123456789"; done
f() { local -I buf; echo "local_I_len=${#buf}"; buf+=yy; echo ${#buf}; }
f; echo ${#buf}
/bin/true {buf}>/dev/null
echo "after_fdredir_len=${#buf}"
{ buf+=zz; echo in=$buf; } {buf}>/dev/null; echo ${#buf}
shopt -s localvar_inherit; g(){ local buf; echo g=${#buf}; }; g
declare -A m=([a]=1 [b]=2)
: "${!m[@]}"
f() { local -I m; m[x]=999; echo "in ${!m[*]}"; }
f
m[x]=42
echo "val=${m[x]} keys=${!m[*]}"
declare -p m
{ m[y]=1; } {m[q]}>/dev/null; declare -p m
