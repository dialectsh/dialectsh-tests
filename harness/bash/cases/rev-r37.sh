a=(1 2); unset "a[@]"; declare -p a; declare -A g=([x]=1 ["*"]=2); unset "g[*]"; declare -p g; s=1; unset "s[@]"; echo st=$?; declare -p s
