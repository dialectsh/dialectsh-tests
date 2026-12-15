# fatal expansion errors: status in children (subshell, substitution, stage, &); a redirection's expansion error in
# a child; dirs/pushd with no working directory; quoted text in an extglob; cd/pushd -- and set -P; read/mapfile -u
# operands; numeric operands of exit/return/shift/break; printf %d 0b; PATH entries ending in /; exec option groups;
# type's options; read -E; dirs --; \U past U+10FFFF
D=${TMPDIR:-/tmp}/mb10.$$; mkdir -p $D/-P $D/x; cd $D
for t in '(echo ${u?}); echo $?' 'x=$(echo ${u?}); echo $?' 'echo ${u?} | cat; echo ${PIPESTATUS[*]}' \
  '{ echo ${u?}; } | cat; echo ${PIPESTATUS[*]}' 'f(){ echo ${u?}; }; f | cat; echo ${PIPESTATUS[*]}' \
  'echo ${u?} & wait $!; echo $?' '{ echo ${u?}; } & wait $!; echo $?' '(echo ${u?}) & wait $!; echo $?' \
  '(/bin/cat <"${u?}"); echo $?' 'cat <"${u?}" | cat; echo ${PIPESTATUS[*]}' '( (echo ${u?}) ; echo in $?); echo $?'; do
  "$BASH" -c "$t" 2>/dev/null; done
shopt -s extglob; touch 'a*b' axb; echo @("a*b"); echo @(a\*b); echo +("a"*b)
cd -- -P; echo "$? ${PWD##*/}"; cd ..; pushd -- -P >/dev/null; echo "$? ${PWD##*/}"; popd >/dev/null
(set -P; mkdir -p r; ln -s r l; cd l; echo "${PWD##*/}"; cd -L ../l; echo "${PWD##*/}")
for u in ' 0' '+0' '2147483648' '0x0' '' '4294967296' '0e0'; do read -u "$u" x <<< hi 2>&1; echo "r$? $x"; mapfile -u "$u" a <<< hi 2>&1; echo "m$?"; done
for v in ' 5' '-5' '0x10' '1e1' '9223372036854775808' '300'; do
  (exit "$v") 2>&1; echo "e$?"; f(){ return "$v"; }; f 2>&1; echo "r$?"
  (set -- a b c d e f g; shift "$v" 2>&1; echo "s$? $#"); for i in 1; do break "$v" 2>&1; done; echo "b$?"; done
for v in 0b10 0B11 0b 0b2 -0b10 0b10x; do printf '%d|%x\n' "$v" "$v" 2>&1; done
(PATH=$D/x/; printf '#!/bin/sh\necho hi\n' > x/prog; chmod +x x/prog; type -P prog | sed "s|$D|D|"; hash prog; hash -t prog | sed "s|$D|D|")
(exec -aalt /bin/sh -c 'echo $0'); (exec -la alt /bin/sh -c 'echo $0'); (exec -x) 2>&1; echo "x$?"
type -Z echo 2>&1; echo "t$?"; type -type echo; type -path sh >/dev/null; echo "p$?"
read -E x <<< hi; echo "$? $x"; dirs -- -l >/dev/null; echo "d$?"
printf '%s' $'<\U00110000>' | od -An -tx1; printf '%b' '<\U80000000>' | od -An -tx1; echo -e '<\U7FFFFFFF>' | od -An -tx1
(mkdir gone; cd gone; rmdir ../gone; dirs 2>&1; echo "d$?"; pushd /tmp 2>&1 >/dev/null; echo "p$?")
for t in 'f() { :; }; f <"${u?}"; echo $?' ': <$((1/0)); echo $?' '/bin/true <"${u?}"; echo $?' 'x=1 <"${u?}"; echo $?' '{ :; } <"${u?}"; echo $?'; do
  "$BASH" -c "$t" 2>/dev/null; echo "s$?"; done
cd /; rm -rf $D
