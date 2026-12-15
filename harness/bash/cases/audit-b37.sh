# "${a[@]:+x}" of an empty array
# is no word next to other text in its quotes, of an array of null elements an empty word that stays next to an
# empty "$@"; set -u names a subscript as it was written
"$BASH" -c 'show() { printf '"'"'%s'"'"' "$#"; for arg do printf '"'"'<%s>'"'"' "$arg"; done; echo; }; a=(); e=; show "${a[@]}$e"; show "${a[@]:+x}$e"; show "${a[@]:+x}"; show "${a[@]:-}"; show x"${a[@]:+x}"; show "${a[@]:+x}"""
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'show() { printf '"'"'%s'"'"' "$#"; for arg do printf '"'"'<%s>'"'"' "$arg"; done; echo; }; set --; a=('"'"''"'"'); show "$@${a[*]:+x}"; show "$@${a[0]:+x}"; show "$@${a[@]:+x}"; show "${a[@]:+x}"; show x"${a[@]:+x}"y
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for c in '"'"'a=(); i=3; echo "${a[$i]}"'"'"' '"'"'a=(); echo "${a[i+1]}"'"'"' '"'"'declare -A d; k=x; echo "${d[$k]}"'"'"' '"'"'a=(); echo "${a[$((1+2))]}"'"'"' '"'"'a=(); i=3; echo "${a[$i]:2}"'"'"' '"'"'a=(); echo "${a[`echo 5`]}"'"'"'; do (set -u; eval "$c"); done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
