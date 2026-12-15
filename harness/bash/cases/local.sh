f() { local test_names=() test_dupes=() inc=(); echo "n=${#test_dupes[@]}"; test_names+=(x); echo "${#test_names[@]}"; }
f
echo "outer ${#test_names[@]}"
g() { local -a arr; arr+=(1 2); echo "${arr[*]}"; local -r ro=5; echo $ro; local -i n=2+3; echo $n; }
g
h() { local x; x=set; declare y=decl; echo "$x $y"; }
h; echo "after:${x-unset}:${y-unset}"
v=global; k() { local v; echo "[${v-unset}]"; v=k; }; k; echo $v
r="$(set -eET; f)"; echo "r=$r"
printf 'file_duplicate_test_names="%q"\n' ""
a=(x y); echo "${a[*]#x}"
