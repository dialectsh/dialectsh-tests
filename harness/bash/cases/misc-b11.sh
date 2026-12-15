# ${v@E} decodes as $'...' does (no \x{...}); read names (a[0]junk], -N into an element); printf -v ends at a NUL;
# IFS with a multibyte character (splitting, read, the $* join); printf %f takes strtold's prefix; %c of an empty
# operand; mapfile -c, read -n -0, kill -l +N, hash -p without a name, disown's usage, unalias -- --; @U/@L in
# the locale; ${v//?(z)/X}; a key @ from an expansion; a substring's length after the offset; ${!ref@Q}; declare
# a[0]=~:~; readonly refuses an element; quoted : . = in a bracket; invalid bytes as characters; IFS whitespace
# then a delimiter across expansions; CDPATH's empty entry; trap -p with a bad signal; shopt -s1; type -t/-p
# order; pushd with too many operands, +0 on one entry, -n +N
export LC_ALL=C.UTF-8
v="a\cBb\x41\e\x{41}\'"; printf '%s' "${v@E}" | od -An -tx1; v="a\0b\c"; printf '%s|\n' "${v@E}"
read -r 'a[0]junk]' <<< hi 2>&1; echo $?; read -N 1 'c[1]' <<< hi; declare -p c
read -N 2 x 'y[1]' <<< hi; declare -p x y; (readonly r; read -N 1 r <<< hi 2>&1; echo $?)
printf -v x "%s\0%s" a b; echo "[$x]" ${#x}
(IFS=é; v="aébéc"; printf "<%s>" $v; echo; read -r x y <<< "aébéc"; echo "$x|$y"; set -- a b; echo "$*"; a=(p q); echo "${a[*]}" ${a[*]})
(IFS=éx; v="aébxc"; printf "<%s>" $v; echo; read -r x y z <<< "aébécé"; echo "$x|$y|$z")
printf '%.2f|' 1.5kg 1.5e3x 0x1.8p1z inf. .5. ' 1.5 ' 1e 1.5e+ 0x1g nanx infinityz 2>/dev/null; echo
printf '%.2f\n' 1.5kg 2>&1; printf '%c' '' 'ab' | od -An -c
mapfile -c 1e1 </dev/null 2>&1; mapfile -c 4294967296 </dev/null 2>&1; mapfile -c ' 5' </dev/null; echo $?
read -n -0 x <<<abc; echo $?; read -n -1 x <<< abc 2>&1; kill -l +15 +143
hash -p /dev/null 2>&1; echo $?; disown -Z 2>&1; echo $?; unalias -- -- 2>&1; echo $?
v=éÄ; printf '<%s>' "${v@U}" "${v@L}"; echo
shopt -s extglob; v=; w=ab; echo "[${v//?(z)/X}]" "${w/?(z)/X}" "${w//*(z)/X}" "${w//+(z)/X}" "${w//@(|a)/X}" "${w//@(|b)/X}"
declare -A aa=([@]=one [q]=two); k=@; printf '<%s>' "${aa[$k]}"; echo
v=a; k=0; : "${v: -2:++k}"; echo "$k"; a=(1 2); : "${a[@]:5:++k}"; echo $k; : "${a[@]:1:++k}"; echo $k
v=abc; declare -n r=v; echo "${!r@Q}" "${!r#?}" "${!r:-x}" "${!r/v/W}" "${!r@U}" "${!r}"
(HOME=/H; declare b[0]=~:~ b[1]+=x~ "b[2]"=~ b[$((1+2))]=~/x; declare -p b; readonly g[0]=~ 2>&1; echo $?)
v=a; printf '<%s>' "${v#[[":"alpha":"]]}" "${v/[[":"alpha":"]]/X}" "${v#[[:alpha:]]}"; echo
x="a.b=c"; echo "${x//"."/-}" "${x//"="/-}"; [[ : == [[":"alpha":"]] ]] && echo y || echo no
v=$'é\xffa'; printf '<%s>' "${#v}" "${v: -2:1}" "${v:0:1}" "${v:1}" | od -An -c
(IFS=' :'; a='x '; b='::y'; c=':y'; printf '<%s>' $a$b $a$c $a""$c x$c $c; echo)
D=${TMPDIR:-/tmp}/mb11.$$; mkdir -p $D/bin; cd $D; CDPATH=:/usr cd bin; echo "${PWD#$D}"; cd $D
trap : EXIT; trap -p bogus EXIT 2>&1; trap - EXIT; shopt -s1 nullglob 2>&1; echo $?
type -tp echo; type -pt echo; type -at true; type -Pt ls
pushd $D/bin $D 2>&1; echo $?; pushd +0 | sed "s|$D|D|g"; pushd -n -0; echo $?
cd /; rm -rf $D
