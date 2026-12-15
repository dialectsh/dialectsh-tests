# operators inside an assignment's subscript, name=( ) only for declaration
# builtins, <( ) inside words and in [[ ]], a quote-aware (( probe, job marks in $( )
a[1<<2]=ok; x=1 b[1|2]=y; c[(1+2)*2]=v; d[1>0?3:4]=w; echo "${a[4]} ${b[3]} ${c[6]} ${d[3]}"
echo a[1<<2]=x <<'E'
E
bash -c 'printf a=(one two)'; echo "rc=$?"
bash -c 'builtin declare b=(3 4)'; echo "rc=$?"
f() { local a=(1 2); declare b=(3); export c=(5); echo "${a[1]} $b"; }; f
for w in 2<(:) x<(:)y a>(:) <(:)<(:); do case $w in *dev/fd/*) echo "psub in word: ${w%%/*}";; *) echo "no psub: $w";; esac; done
[[ -r <(:) ]] && echo readable; [[ a < b ]] && echo lt
cat < <(echo w)
((echo '))'); echo ok)
(( '1' )); echo "rc=$?"
sleep 1 & sleep 1 & echo "$(jobs)"; jobs | cat; kill %1 %2; wait 2>/dev/null
# an imported function with backslash-newlines keeps its closing brace; inside "…" one vanishes too
env 'BASH_FUNC_f8%%=() { echo a \
b; echo "x \
y"; }' "$BASH" -c 'f8; declare -f f8'
f8b() { echo "p \
q"; }
declare -f f8b
# / 04.7: a multi-line eval (or trap) runs a unit at a time: an alias or extglob set on one line applies to
# the next; a cached eval text is parsed again where the options differ
shopt -s expand_aliases
eval 'alias hi15="echo HI"
hi15'
eval 'shopt -s extglob
echo @(a|b)15'
s15='alias w15="echo W"
w15
unalias w15'
eval "$s15"; eval "$s15"
for i in 1 2; do eval "alias q$i='echo Q$i'
q$i"; done
shopt -u expand_aliases
