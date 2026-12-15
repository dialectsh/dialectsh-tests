# parser: here-documents at the end, in $( ), continued delimiters; quotes over lines; -n; arrays as text
cat <<END
first
E\
ND
echo after
END
echo "$(cat <<X)"
in-subst
X
echo x'\
y' 'a\
b'
printf ':\nif true; then\n' > bad.sh; bash -n bad.sh; echo "n=$?"
printf 'echo a\necho b\n' > ok.sh; bash -n ok.sh; echo "n=$?"
declare -a "x=(one two)"; echo "${#x[@]} ${x[1]}"
n=y; declare -a "$n=([2]=b [0]=\"a c\")"; declare -p y
declare -a d=("$(printf x)" "$(echo y)"); echo "${d[@]}"
a=(4); ((a[0]++)); echo "${a[0]}"; echo $((a[0]--)) "${a[0]}"
declare -A c; for w in x y x; do ((c[$w]++)); done; echo "${c[x]} ${c[y]}"
cat <<E
unterminated
