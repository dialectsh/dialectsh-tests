[[ 08 -eq 8 ]]; echo t=$?
[[ 1/0 -eq 8 ]]; echo t=$?
[[ x+ -eq 8 ]]; echo t=$?
f(){ [[ 08 -eq 8 ]]; echo in=$?; }; f; echo out
[[ 08 -eq 8 ]] || echo orbranch
echo $(( 08 )); echo notreached
[[ 1 -eq 08 || -n x ]]; echo "or=$?"
[[ 1 -eq 08 && -n x ]]; echo "and=$?"
[[ ! 1 -eq 08 ]]; echo "not=$?"
