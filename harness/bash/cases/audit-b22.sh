# set -n, set +B, set -u with ${#a[i]} and x+=,
# getopts within a word after OPTIND or set --, leaving posix mode, local - and inherit_errexit, cd (-L falling
# back, cdable_vars, //, CDPATH), source (nested arguments, -p, directories, binary text and NUL bytes, caller,
# RETURN traps, bash_source_fullpath), LINENO in loops and RETURN traps, BASH_ALIASES, local BASH_ARGV0, aliases
# (reserved words, after f(), a blank-ended alias before quoted words, before a redirection), type -f, umask,
# an arithmetic comma list cut short, empty associative keys through printf -v and read
"$BASH" -c 'read -r -t .05 x </dev/zero; printf '"'"'%s <%s>\n'"'"' "$?" "$x"
# => 142 <>
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ read -a bad-name 2>/dev/null; s=$?; read x; echo "$s $x"; } <<< $'"'"'one\ntwo'"'"'
# => 1 two
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=old; declare -rn r=a
read r 2>/dev/null <<< new; printf '"'"'%s %s\n'"'"' "$?" "$a"
# => 0 new
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(old); declare -n r='"'"'a[1]'"'"'
read -a r 2>/dev/null <<< one; echo "$? $a"
mapfile -t r 2>/dev/null <<< two; echo "$? $a"
# => 1 old
# => 1 old
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly b=keep REPLY=old; c=old
read a b c 2>/dev/null <<< '"'"'1 2 3'"'"'; echo "$? $a $b $c"
read 2>/dev/null <<< new; echo "$? $REPLY"
# => 2 1 keep old
# => 2 old
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cb(){ unset a; }; mapfile -tc1 -C cb a <<< line; echo "$? ${a[0]-unset}"
# => 0 line
cb(){ readonly a; }
{ mapfile -tc1 -C cb a 2>/dev/null; s=$?; read x; echo "$s <${a[*]}> <$x>"; } <<< $'"'"'one\ntwo'"'"'
# => 1 <> <two>
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -ai a=(7 8); read -a a <<< '"'"'3 a[0]+1'"'"'; printf '"'"'%s %s\n'"'"' "$?" "${a[*]}"
# => 0 3 4
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'a\\\0b:c\n'"'"' | { read -n2 x; s=$?; read y; printf '"'"'%s <%s> <%s>\n'"'"' "$s" "$x" "$y"; }
# => 0 <ab> <:c>
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for t in '"'"'+.05'"'"' '"'"' .05 '"'"'; do TMOUT="$t" read x < <(sleep .2); echo "$?"; done
# => 142
# => 1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(old); mapfile a 0<&- 2>/dev/null; echo "$? ${#a[@]}"
# => 0 0
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -c '"'"'read -u3 x 3>/dev/null'"'"' probe
# stderr: probe: line 1: read: 3: read error: Bad file descriptor
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read -n 90000000000000000000 2>/dev/null; echo "after $?"
# => after 1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=old; read -t .0000001 x <<< new; echo "$? $x"
# => 0 old
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read -a BASH_ALIASES 2>/dev/null <<< '"'"'demo value'"'"'; echo "$? ${BASH_ALIASES[demo]-missing}"
mapfile -t BASH_VERSINFO 2>/dev/null <<< changed; echo "$? ${BASH_VERSINFO[0]}"
# => 1 missing
# => 1 5
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mapfile '"'"''"'"' 2>/dev/null; echo "$?"
# => 2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mapfile -n bad -Z 2>/dev/null; echo "$?"
# => 1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias true='"'"'echo old'"'"'
f() { echo "<$(true)>"; }
unalias true; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias say='"'"'echo old'"'"'
echo "$(alias say='"'"'echo new'"'"'
say)"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias echo='"'"'echo alias'"'"'
cat <<END
$(echo ok)
END
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias bad='"'"'('"'"'
false && echo "$(bad)"
echo ok
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias noop='"'"''"'"'
false; noop
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias p='"'"'echo '"'"' w=ok
p "$(echo a)" w
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias c='"'"':'"'"'
set -v
c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias a=x; alias -pp; alias -Z
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias x='"'"'echo old'"'"'
f() { echo "$(x)"; }
[[ $(declare -f f) == *'"'"'$(x)'"'"'* ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias true=false
coproc true; wait "$!"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias a=old; BASH_ALIASES[a]+=x; alias a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias p='"'"'echo '"'"' w=ok
p <"/dev/null" w
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias p='"'"'echo '"'"' w=ok
p ${v:-'"'"'arg'"'"'} w
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; shopt -u expand_aliases; set -o posix
shopt -p expand_aliases
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias a=$'"'"'a\tb'"'"'; command -v a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASH_ALIASES['"'"'bad/name'"'"']=x; alias
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias m=$'"'"'echo "a\nb"; echo "$LINENO"'"'"'
m
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f() { echo base; }
alias f='"'"'if (( BASH_SUBSHELL )); then echo inner; else echo "$(f)"; fi'"'"'
f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias n='"'"'!'"'"'
: && n false
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias feed='"'"'cat <'"'"'
feed<<hello
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias p='"'"'[[ '"'"' x=ok
p x == ok ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias p='"'"'echo '"'"' a='"'"' '"'"' b=x
p a b b
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set --; suffix=; set -- "$@$suffix"; printf %s "$#"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS='"'"' :'"'"'; set -- '"'"'a '"'"' :b; printf '"'"'<%s>'"'"' L$@R L$*R
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=; set -- a b; case '"'"'a b'"'"' in "$@") printf hit;; *) printf miss;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS='"'"'['"'"'; x='"'"'['"'"'; set -- $x; printf '"'"'%s:<%s>'"'"' "$#" "$1"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/old; HOME=/new P=~/bin /usr/bin/printenv P
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; echo p=~/{a,b}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v='"'"'one two'"'"'; export p={a,b}-$v; echo "$p"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export n={3..3}; echo "$n"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo {a\,b},c}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo {-1..9223372036854775807..9223372036854775807}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf -v z '"'"'%0100d'"'"' 0; eval "set -- {$z..0}"; echo "${#1}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=0; until ((++i>2)) || continue; do :; done; echo "a $i"; i=0; until ((i++)) && break; do false; done; echo "c $? $i"; for i in a; do for j in b; do ! break 2; done; done; echo "e $?"; for i in a; do ! continue; done; echo "g $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=0; until false; ((i++<2)) && continue; do echo body$i; false; done; echo "s $? $i"; i=0; while ((i++<3)) && continue; do echo body; done; echo "b $i"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for f in <(echo hi); do cat "$f"; done; for f in <(:); do [[ -p $f ]] && echo pipe; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap "false; return" USR1; kill -USR1 $$; echo after; }; f; echo "1 $?"; k(){ trap "false; return" ERR; (exit 4); echo after; }; k; echo "4 $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -k; g(){ echo "$#/$v"; }; g a v=2 b; echo "${v-unset}"; echo v=3; set +k; echo v=4; declare v=w${%x} 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly s=A; declare -u s; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for c in '"'"'if x=3 true; then echo t; fi'"'"' '"'"'x=3 || echo g'"'"' '"'"'(x=3 true; echo sub); echo sub $?'"'"' '"'"'x=3 eval :; echo ev'"'"' '"'"'if read x <<< 1; then :; fi; echo a'"'"' '"'"'declare x=1 || echo b'"'"' '"'"'if ((x=3)); then :; fi; echo e'"'"' '"'"'for x in 1; do :; done; echo f'"'"' '"'"'readonly x=2 || echo r'"'"' '"'"'mapfile x </dev/null || echo m'"'"' '"'"'f(){ local x=1; echo l; }; f || echo l2'"'"'; do "$BASH" -c "readonly x; set -e; $c" 2>&1; echo "rc=$?"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for c in '"'"'if (( $(false; echo 1) )); then echo t2; else echo f2; fi'"'"' '"'"'case $(false; echo 1) in 1) echo one;; *) echo other;; esac || :'"'"' '"'"'for i in $(false; echo 1); do echo i$i; done || :'"'"' '"'"'[[ $(false; echo 1) ]] || echo c1'"'"' '"'"'x=$(false; echo 1) || echo "a $?"; echo "[$x]"'"'"'; do "$BASH" -c "set -e; shopt -s inherit_errexit; $c" 2>&1; echo "rc=$?"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for b in '"'"'false'"'"' '"'"'(exit 3)'"'"' '"'"'{ false; }'"'"'; do "$BASH" -c '"'"'set -e; trap '"'"'"'"'"'"'"'"'echo "[$1] [${FUNCNAME[*]}] [$x] $?"'"'"'"'"'"'"'"'"' EXIT; f(){ local x=loc; '"'"'"$b"'"'"'; }; g(){ local y=1; f "$@"; }; x=glob; set -- top; g arg'"'"' 2>&1; echo rc=$?; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read -r -t .05 x </dev/zero; echo "$? <$x>"; x=old; read -t .0000001 x <<< new; echo "$? $x"; TMOUT=.0000001; read x <<< new2; echo "$? $x"; unset TMOUT; for t in '"'"'+.05'"'"' '"'"' .05 '"'"'; do TMOUT="$t" read x < <(sleep .2); echo $?; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(old); declare -n r="a[1]"; read -a r <<< one; echo "$? $a"; mapfile -t r <<< two; echo "$? $a"; read -a BASH_ALIASES <<< "demo value"; echo "$? ${BASH_ALIASES[demo]-missing}"; mapfile -t BASH_VERSINFO <<< changed; echo "$? ${BASH_VERSINFO[0]}"; a=(old); mapfile a 0<&-; echo "$? ${#a[@]}"; read x <&-; echo "r $?"; declare -n q=z; readonly z; read q <<< 1; echo "q $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly r; read -N 1 r <<< hi; echo $?; read r <<< hi; echo $?; read -N1 r q <<< hi; echo $?; read q r <<< hi; echo $?; read r q <<< "a b"; echo $?; readonly REPLY; read -N1 <<< x; echo $?; read <<< x; echo $?; read REPLY <<< x; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ read -a bad-name; s=$?; read x; echo "$s $x"; } <<< $'"'"'one\ntwo'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cb(){ unset a; }; mapfile -tc1 -C cb a <<< line; echo "$? ${a[0]-unset}"; cb(){ readonly a; }; { mapfile -tc1 -C cb a; s=$?; read x; echo "$s <${a[*]}> <$x>"; } <<< $'"'"'one\ntwo'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -ai q=(7 8); q=(3 q[0]+1); echo "${q[*]}"; q=(5 q[1]+1 q[0]); echo "${q[*]}"; read -a q <<< "3 q[0]+1"; echo "${q[*]}"; q+=(q[0]+q[1]); echo "${q[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read -n 90000000000000000000; echo "after $?"; mapfile ""; echo "$?"; mapfile -n bad -Z; echo "$?"; mapfile -Z -n bad; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'a\\\0b:c\n'"'"' | { read -n2 x; s=$?; read y; printf "%s <%s> <%s>\n" "$s" "$x" "$y"; }; printf '"'"'a\\\0\0\nb\n'"'"' | { read x; echo "<$x>"; }
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set --; s=; f(){ printf "%s," "$#"; }; f "$@$s"; f "$s$@"; f "$@"""; f "$@"$s; f ""$s"$@"; f "${@}${s}"; f "$@x"; f "${s}$@${s}"; f "$*$s"; a=(); f "${a[@]}$s"; f "$@${s:-}"; set -- 1; f "$@$s"; set -- "" ""; f "$@$s"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=" :"; set -- a :b; printf "<%s>" $@; set -- "a:" :b; printf "<%s>" $@; set -- "a " " :b"; printf "<%s>" $@; set -- "" :b; printf "<%s>" $@; set -- "a " :b; printf "<%s>" L$@R; set -- "a: " :b; printf "<%s>" $@; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS="["; x="["; set -- $x; printf "%s:<%s>" "$#" "$1"; set -- a b; for I in " " ":" "" unset; do if [ "$I" = unset ]; then unset IFS; else IFS=$I; fi; for s in "a b" a ab; do case "$s" in "$@") printf "[%s]" "$s";; esac; done; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'alias a=x; alias -pp; alias -Z; echo rc=$?; alias a=old; BASH_ALIASES[a]+=x; alias a; BASH_ALIASES["bad/name"]=x; echo $?; alias; set -o posix; shopt -u expand_aliases; set -o posix; shopt -p expand_aliases
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo {a{b,c}}; echo {a}{b,c}; echo {a,b}c}; echo {a\,b},c}; echo {x},y}; echo {{a,b}}; echo x{}y,z}; echo {a..}b,c}; echo {-1..9223372036854775807..9223372036854775807}; printf -v z "%0100d" 0; eval "set -- {$z..0}"; echo "${#1}"; echo {-05..3..4} {08..10}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; export p=~/{a,b}; echo $p; v="1 2"; export q={a,b}$v; echo $q; export n={3..3}; echo $n; echo p=~/{a,b} x{a,b}=~ {~,x}; set -f; v="* x"; export s={a,b}$v; echo "$s"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/old; HOME=/new P=~/bin printenv P; HOME=/x Q=a:~ printenv Q
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; alias p="for i in " x="a " y=b z=c
p x y z; do echo -n "$i"; done; p y x z; do echo -n "$i"; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
