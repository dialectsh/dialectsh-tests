# bash's dynamic and startup variables: names listed with ${!prefix*} and compgen -v, the associative views
# (dialectsh sets DIALECTSH_VERSION in every shell, spec/00-naming.md; bash has none)
unset DIALECTSH_VERSION
echo ${!BASH*} | tr " " "\n" | grep -v LOADABLES | tr "\n" " "; echo ${!E*} ${!S*} ${!R*} ${!H*} ${!L*} ${!G*} ${!D*}
compgen -v BASH | grep -v LOADABLES; compgen -v COMP
f() { compgen -v FUNC; echo ${!FUNC*}; }; f; compgen -v FUNC; echo "st=$?"
declare -p COMP_WORDBREAKS HISTCMD BASH_ARGV BASH_ARGC
echo "[$BASH_EXECUTION_STRING]" "${BASH_MONOSECONDS:+mono}"
cd /tmp && pushd / >/dev/null && echo "${DIRSTACK[@]}" "${#DIRSTACK[@]}" && popd >/dev/null
shopt -s expand_aliases
for a in ls cat cp mv rm sed awk grep head tail sort uniq wc tr cut env date id tee; do alias $a=x$a; done
echo "${!BASH_ALIASES[@]}"; echo "${BASH_ALIASES[ls]}" "${#BASH_ALIASES[@]}"; unalias cp; echo "${!BASH_ALIASES[@]}"
BASH_ALIASES[zz]=yy; alias zz; unalias -a
for c in ls cat cp mv rm sed awk grep head tail sort uniq wc tr cut env date id tee; do hash $c; done
echo "${!BASH_CMDS[@]}"; echo "${BASH_CMDS[ls]}"; BASH_CMDS[qq]=/bin/true; hash -t qq; qq; echo "st=$?"
declare -p SECONDS HISTCMD BASH_SUBSHELL BASH_ALIASES BASH_ARGC; declare -p RANDOM SHELLOPTS | sed 's/=.*//'
# (GROUPS and id -G hold the same groups; their order is the host's, and in the sandbox's user namespace the
# unmapped groups all read as 65534, which GROUPS repeats and GNU id -G prints once)
[ "$(printf '%s\n' "${GROUPS[@]}" | sort -nu)" = "$(id -G | tr ' ' '\n' | sort -nu)" ] && echo groups-ok; [ "$GROUPS" = "$(id -g)" ] && echo gid-ok
# set's listing quotes only what needs it; _ is set once a command completes (builtins, eval, traps included)
a=; b=x.y/z:w,v@u%t+s=r-q_p; c="a b"; d="~x"; e="x~"; f="a*"; g="#a"; h="a#"; i="!a"; j="a^b"; k="{a"; l="a]"; n="[a"; o="a}"; p=$'t\tq'
set | grep "^[a-p]="
true p q; declare -p _; eval "true a b" x; echo $_; g(){ :; }; true q; g; echo "$_"
trap 'echo D:$_' DEBUG; true a b; declare -p _; trap - DEBUG
trap 'echo E:$_' ERR; false z; echo $_; trap - ERR
cd / && cd /tmp && declare -p OLDPWD
