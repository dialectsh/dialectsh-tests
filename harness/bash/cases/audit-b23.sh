# case patterns with [, BASH_COMMAND
# for case and select, declare -f of a pattern esac, errexit in $( ) of patterns, RANDOM (no value twice running,
# += as an integer, listings), FUNCNAME and the other no-assignment variables, BASH_SUBSHELL assigned, ignored
# dynamic assignments, for (( ;; )) with $( ; ), PIPESTATUS in (( )) and [[ ]], ** by squaring,
# command_not_found_handle (assignments, depth, command -p), execfail with redirections, PATH unset, EXECIGNORE,
# hash with a temporary PATH and command -p, exec as a function in posix mode, select input, declare +n, local -I
"$BASH" -c 'case "tag[" in
tag[) echo nl;; esac; case "b[" in a) ;; b[) echo semi;; esac; case "c[" in (c[) echo paren;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case x in x) case "d[" in d[) echo nest;; esac; a[1]=v; echo ${a[1]};; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c ': b; case ${y=$BASH_COMMAND} in *) ;; esac; echo "[$y]"; : c; select z in ${w=$BASH_COMMAND}; do break; done </dev/null 2>/dev/null; echo "[$w]"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f() { case "$1" in (esac) :;; (in|x) echo;; esac; }; declare -f f; eval "$(declare -f f)"; echo rc=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; shopt -s inherit_errexit; if case x in $(false; printf x)) printf hit;; esac; then :; fi; echo rc=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'RANDOM=43073; echo "$RANDOM $RANDOM"; RANDOM=1; RANDOM+=1; echo $RANDOM; echo $RANDOM; RANDOM+=2; echo $RANDOM; SECONDS=7; SECONDS+=2; echo $SECONDS
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'RANDOM=5; for i in {1..3000}; do echo $RANDOM; done | uniq -d | wc -l
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ declare FUNCNAME; echo "a $?"; declare -a FUNCNAME; echo "b $?"; typeset GROUPS=1; echo "g $?"; declare -g FUNCNAME=1; echo "gg $?"; local FUNCNAME=1; echo "l $?"; FUNCNAME=(x) BASH_SOURCE=(y) BASH_LINENO=(99); FUNCNAME[0]=q; echo "$FUNCNAME ${BASH_LINENO[0]}"; }; f; declare FUNCNAME=1; echo "top $? ${FUNCNAME-u}"; declare GROUPS=1; echo "tg $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASH_SUBSHELL=7; echo $BASH_SUBSHELL; (echo $BASH_SUBSHELL; BASH_SUBSHELL=x; (echo $BASH_SUBSHELL)); echo $(echo $BASH_SUBSHELL); BASH_SUBSHELL=-3; (echo $BASH_SUBSHELL)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare | grep -E "^(RANDOM|SECONDS)"; set | grep -E "^(RANDOM|SECONDS)"; echo a; RANDOM=4; SECONDS=3; declare | grep -E "^(RANDOM|SECONDS)"; set | grep -E "^(RANDOM|SECONDS)"; echo b; declare -p RANDOM SECONDS; : $RANDOM $SECONDS; declare -p | grep -E " (RANDOM|SECONDS)="
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'RANDOM=1; : "${!RAN@}"; echo "$RANDOM"; unset RANDOM; echo "[${!RAN@}]"; unset SECONDS; echo "[${!SEC@}]"; RANDOM=3; echo "[${!RAN@}] $RANDOM"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASHPID=-1 SRANDOM=-1 EPOCHSECONDS=-1 EPOCHREALTIME=-1 BASH_COMMAND=-1 HISTCMD=-1 BASH_MONOSECONDS=-1; for n in BASHPID SRANDOM EPOCHSECONDS EPOCHREALTIME BASH_COMMAND HISTCMD BASH_MONOSECONDS; do [[ ${!n} == -1 ]] && echo "$n same"; done; unset SRANDOM; SRANDOM=5; echo $SRANDOM; f(){ local BASHPID=3; echo $BASHPID; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for ((i=$(echo 0; :);;i++)); do echo "k=$i"; ((++n==2)) && break; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false | true; ((PIPESTATUS[0])); echo "rc=$? ${PIPESTATUS[*]}"; false | true; (( x = PIPESTATUS[0] )); echo $x; false|true; [[ ${PIPESTATUS[0]} == 1 ]]; echo $? ${PIPESTATUS[*]}; false | true; ((1/0)); echo "${PIPESTATUS[*]}"; false|true; ((0)); echo "${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo $((3**9223372036854775807)) $((2**63)) $((7**0)) $((-3**3)) $((2**62)) $(( (-2)**63 )) $((5**3)) $((0**0)) $((10**19))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command_not_found_handle() { echo "${tag-unset} $BASH_SUBSHELL"; env | grep -c ^tag=; return 42; }; tag=ok review_missing; echo $?; echo ${tag-u}; ( review_missing ); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s execfail; exec __dsh_missing >/dev/null 2>&1; echo resumed; exec __m2 2>/dev/null; echo r2 $?; exec 3>/dev/null; echo hi >&3; echo ok
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mkdir d; cd d; : > hosts; unset PATH; command -v hosts; echo $?; hash hosts; echo $?; type hosts; hosts; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'EXECIGNORE="*/uname"; command -v uname; echo $?; type -P uname; echo $?; EXECIGNORE="/usr/bin/uname:/bin/uname"; uname -s; echo $?; EXECIGNORE=; uname -s; EXECIGNORE="/usr/bin/[x-z]name"; command -v uname
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'function exec { echo fn; }; exec 3>&1; echo a >&3; set -o posix; exec 4>&1; echo via >&4; exec
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command_not_found_handle() { echo "handled $1"; return 42; }; command -p review_missing a; echo $?; command review_missing; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'hash -p /bin/false uname; PATH=/bin uname -s; echo $?; hash -t uname; hash -r; PATH=/bin command uname -s; hash -t uname 2>/dev/null; echo $?; PATH=/bin eval uname >/dev/null; hash -t uname; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'hash -p /bin/true review_missing; command -p review_missing; echo $?; command -p uname -s; hash -t review_missing; hash -t uname
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(one two); declare -n p=a r="p[1]"; echo "${r-unset}"; declare -n r2=x; x=old; declare +n r2=new; declare -p r2 x; declare -a b; f(){ local -I b; declare -p b; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'g(){ :; }; export -pf g; declare -pF g; h(){ local -; local -p; local a=1; local -p; }; h; readonly -a ra="(one two)"; declare -p ra
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for inp in '"'"' 1 '"'"' '"'"'+1'"'"' '"'"'1.0'"'"' '"'"'\1'"'"' '"'"'1x'"'"' '"'"' '"'"'; do printf '"'"'%s\n'"'"' "$inp" | "$BASH" -c '"'"'select x in a b; do echo -n "<$x,$REPLY>"; break; done'"'"' 2>/dev/null; done; echo; printf '"'"'1\n'"'"' | "$BASH" -c '"'"'PS3=; select x in a; do REPLY=; done'"'"' 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
