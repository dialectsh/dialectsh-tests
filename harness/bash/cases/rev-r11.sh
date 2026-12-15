f(){ local -; set -u +B; shopt -s nullglob; echo "in $-"; }; set -B; f; echo "out $-"; shopt -p nullglob
g(){ local - x=1; set -f; echo "$x $-"; }; g; echo "$-"
