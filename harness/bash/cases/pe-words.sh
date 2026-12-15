# parameter expansion words in double quotes: a single quote is text but ends where bash's scan says; $'' under extquote
y='a  b'
echo "1${u-'}'}" "2${u-'"x'}" "3${u-'"$y"'}" "4${u-'\"'}" "5${u-'x"y"z'}" "6${u:-'"'}" "7${u-'$(echo "q}")'}"
printf '[%s]\n' "${x:-$'a\tb'}" "${x:-$'q'}" "${x#$'\t'}"
shopt -u extquote; printf '[%s]\n' "${x:-$'a\tb'}"; shopt -s extquote
f() { echo "${x:-$'a\tb'}" "${x-'"x'}" "${x:-$(echo   a;echo b)}"; }; declare -f f
(set -o posix; printf '[%s]\n' "${x:-$'a\tb'}")
# substrings: a scalar as name[@]; nothing at or past the end checks no length
s=hello; echo "${s[@]:0:2} ${s[@]:1} ${s[*]:1:-1} ${#s[@]}"; (echo "[${s[@]:2:-9}]") 2>&1 | sed 's/^.*: //'
declare -A as=([x]=1) ea=(); arr=(a b c)
echo "[${as[@]:2:-1}] [${ea[@]:0:-1}] [${arr[@]:3:-1}] [${nosuch[@]:0:-1}]"; (echo "${as[@]:1:-1}") 2>&1 | sed 's/^.*: //'
# patsub_replacement off: the replacement as it is
x=abc; r='\\'; t='\&'; shopt -u patsub_replacement
echo "${x/b/$r}" ${x/b/$r} "${x/b/$t}" "${x/b/\\}" ${x/b/'\&'} ${x/b/&}; shopt -s patsub_replacement
# ${u:?word}: what expansions give is split, the text is not; joined by spaces
set -- 'p  q' r; z='a:b'
for c in ': ${u:?$y}' ': "${u:?$y}"' ': ${u:?x"$y"*}' ': ${u:?$@}' 'IFS=:; : ${u:?$y:c}' 'IFS=:; : ${u:?$z}' ': ${u:?a   c}'; do (eval "$c") 2>&1 | sed 's/^.*: //'; done
# posix mode: a single quote there is text only
(set -o posix; eval 'echo "${var-'"'}'"'}" "${e:-'"'"'}"')
