# builtins that assign
# to GROUPS or FUNCNAME fail, read -n0 on a closed descriptor, ~0 and ~-N as $PWD, tildes on the left of =~, in
# an associative array's keys and in [k]=v values (not in posix mode), PATH tildes in posix mode, BASH_ENV's
# tilde, name[a[0]]= arguments; a backquoted comment runs, $? of a command substitution does not outlive [[ ]],
# assignments stay when a redirection fails, posix $? in assignments, $(< $@) in posix mode, blanks in N>&word
"$BASH" -c 'for c in '"'"'read GROUPS <<< x'"'"' '"'"'read a GROUPS <<< "x y"'"'"' '"'"'read GROUPS a <<< "x y"'"'"' '"'"'read -a FUNCNAME <<< x'"'"' '"'"'mapfile BASH_LINENO <<< x'"'"' '"'"'printf -v FUNCNAME x'"'"' '"'"'printf -v "GROUPS[1]" x'"'"' '"'"'for GROUPS in 1 2; do echo body; done'"'"' '"'"'unset GROUPS; read GROUPS <<< x; echo "$GROUPS"'"'"'; do (eval "$c"; echo "$c: $?"); done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=old; read -N0 x <&-; printf '"'"'%s <%s>\n'"'"' "$?" "$x"; x=old; read -n0 x </dev/null; printf '"'"'%s <%s>\n'"'"' "$?" "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd /tmp >/dev/null; PWD=/v; echo ~0 ~1 ~-1 ~-0 ~+0; PWD=; echo "[~0]" ~+; unset PWD; echo ~0 ~+0 ~-1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; [[ p=~ =~ /h ]]; echo $?; [[ ~/x =~ ^/h/ ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; declare -A d=([~]=1 [x~]=2 ["~"]=3 [~/a b]=4); d[~/b]=5; d[\~]=6; d[~]+=7; declare -p d; echo "${d[~]} ${d[~/b]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; declare -A d; read "d[~]" <<< v; printf -v "d[~/x]" w; declare -p d; unset "d[~]"; declare -p d; f(){ local -A e=([~/y]=1); declare -p e; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; a=([0]=x:~ [1]=~:y [2]=~); echo "${a[@]}"; set -o posix; b=([0]=x:~ [1]=~:y [2]=~ ~/z); echo "${b[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; unset u; a=([0]=${u:-x:~}); echo "${a[0]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/usr; PATH="~/bin"; command -v ls >/dev/null; echo $?; set -o posix; command -v ls; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/; CDPATH="~/usr"; set -o posix; cd bin >/dev/null; echo $? $PWD
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; set -f; echo a[b[0]]=~ a[1]=~ a[1]+=~ a[1]x=~ a[[]=~ a[1]]=~
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(exit 7)`# ignore`; echo $?; x=$(exit 7)`  `; echo $?; x=$(exit 7)$(); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ -z $(exit 7) ]]; "$@"; echo $?; (( $(exit 7)0 )); "$@"; echo $?; case $(exit 7) in *) ;; esac; "$@"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=ok $(false) </dev/null/x; echo "$?:${x-unset}"; y=ok "$@" </dev/null/x; echo "$?:${y-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; x=$(false) y=$? >/dev/null; echo "$y:$?"; x=$(< $f) y=$?; echo "$y:$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; set -- "/dev/nul[l]"; x=$(< $@); echo $?; cat < $@; echo $?; set -- a b; cat < $@; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/H; x=$(< ${u:-a:~})
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; x=$(</dev/null) y=${PIPESTATUS[0]}; echo "$y"; false | true; x=$(</dev/null) y=${PIPESTATUS[*]}; echo "$y"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset PRETTY_NAME; HOME=/etc BASH_ENV='"'"'~/os-release'"'"' "$BASH" --norc -c '"'"'[[ -n $PRETTY_NAME ]]'"'"' </dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=" 1 "; { printf ok 2>&"$x"; } 2>/dev/null; echo " $?"; read y 0<&" 0" 2>/dev/null <<< a; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
