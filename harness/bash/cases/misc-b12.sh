# wait's options as getopt reads them; source -pDIR; export -p and readonly -p with operands; test -v of @ and *
# in an associative array; read -a and mapfile keep the array's attributes and refuse an associative one; mapfile
# -C reads as the lines are taken; unset -n with -v; printf * width out of range at the 64-bit ends
(exit 7) & wait -npid "$!"; echo "$? ${pid:+set}"
wait -x 2>&1; echo $?; wait -fp 2>&1; echo $?
D=${TMPDIR:-/tmp}/mb12.$$; mkdir -p $D; echo 'echo sourced "$@"' > $D/s.sh; source -p$D -- s.sh a; echo $?; rm -rf $D
export -p x=1 y; declare -p x y; export -p 1a 2>&1; echo $?; readonly -p xr=1 yr; declare -p xr yr
a=(1 2); test -v "a[@]"; echo $?; b=(); test -v "b[@]"; echo $?; declare -A c=([x]=1); test -v "c[*]"; echo $?
declare -A d=(["*"]=1); test -v "d[*]"; echo $?; [[ -v c[@] ]]; echo $?
declare -A ra=([k]=old); read -a ra <<< "x y" 2>&1; echo $?; declare -p ra
declare -i rb=7; read -a rb <<< "2+3 4"; declare -p rb; declare -u rd; read -a rd <<< "ab cd"; declare -p rd
declare -A m; mapfile m <<< x 2>&1; echo $?; declare -u mu; mapfile -t mu <<< ab; declare -p mu
declare -i mi=7; mapfile -t mi <<< '2+3'; declare -p mi
mapfile -t -C 'read -r discard; :' -c1 ma <<< $'a\nb\nc'; declare -p ma
mapfile -n 2 -s 1 -C 'echo cb' -c1 mb <<< $'a\nb\nc\nd'; declare -p mb
v=ok; declare -n r=v; unset -nv r; declare -p v r 2>&1
printf '%*s|\n' 9223372036854775807 x 2>&1; printf '%*s|\n' 99999999999999999999 x 2>&1
