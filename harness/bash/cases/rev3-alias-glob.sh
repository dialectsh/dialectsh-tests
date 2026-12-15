# aliases, extglob/globstar/nocaseglob/failglob, lastpipe, EXIT trap scope in subshells
shopt -s expand_aliases
alias e="echo " w=world s="echo S;" p="(echo P)"
e w; s e w; p; a=1 e w; alias; type e
f() { e w; }; f
eval 'alias z="echo Z"
z 4'
D=$(mktemp -d) && cd "$D" || exit 1
mkdir -p d/e x.d && touch d/e/f f a b c .h d/.hid ab abc AB x.d/y && ln -s d lnk
shopt -s globstar extglob
echo **/f; echo d/**; echo **; echo d/**/; echo **/
echo @(a|c) !(x*|d|f); echo +(a|b) *(a)c ?(a)b; echo d/@(e)/f
shopt -s nocaseglob; echo a[b]; echo A*; shopt -u nocaseglob
shopt -s dotglob; echo !(?|??|*.d); echo **/.hid; shopt -u dotglob
echo "@(a)" '!(b)' \!\(b\) x@(a)
(shopt -s failglob; echo zz*; echo notreached); echo "fail=$?"
shopt -s lastpipe; printf 'x\ny\n' | while read v; do last=$v; done; echo "last=$last"; shopt -u lastpipe
cd / && rm -rf "$D"
( trap 'echo T3 >&2' EXIT; exit 1 2>/dev/null )
( trap 'echo T4 >&2' EXIT; eval 'exit 1 2>/dev/null' )
true | { trap 'echo T5 >&2' EXIT; exit 1 2>/dev/null; }
eval 'true | { trap "echo T6 >&2" EXIT; exit 1 2>/dev/null; }'
echo end
