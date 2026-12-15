# local -I and localvar_inherit: the value and attributes of the variable hidden (not a reference: its name);
# a compound declare value split by the IFS of its expansion, not one assigned before the command
cd "$(mktemp -d)"
g=gv; declare -i n=5; declare -ax a=(one two); declare -A m=([k]=v); declare -n ref=g; export e=1; readonly r=1
f() { local -I g; declare -p g; local -I n; n+=1; declare -p n; local -I -a a; declare -p a; local -I -A m; declare -p m; local -I ref; declare -p ref; local -I e=2; declare -p e; local -I u; declare -p u; local -I v+=" +more"; echo "[$v]"; }
v=base; f; declare -p g n a m e v
h() { local -I r; declare -p r; }; h
shopt -s localvar_inherit; k() { local g n; echo "[$g] [$n]"; }; k
mkdir -p sub; pushd sub >/dev/null; before=${#DIRSTACK[@]}; d() { local -I -a DIRSTACK; echo "inherited=$(( ${#DIRSTACK[@]} == before ))"; }; d; popd >/dev/null
X=a:b; IFS=: declare -a arr=($X) b=$X; declare -p arr b; IFS=: declare -a c+=($X); declare -p c
rmdir sub; cd /
