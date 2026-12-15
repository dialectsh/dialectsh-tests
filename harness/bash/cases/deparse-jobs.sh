# bash's text of commands (declare -f, export -f, jobs, $BASH_COMMAND), job marks, wait and signals, ps rows
f() { if true;then echo "a b" 'c'|cat>/dev/null 2>&1;elif false;then :;else x=1 y=$((2+3)) env;fi; for i in 1 "2";do (exit 3);done;while ! false;do break;done; until true;do :;done; case $1 in a|b) echo ab;; *) ;& esac; { echo g; } >&2; [[ -n $x && ! ( -z "$y" || a == b* ) ]]; (( i++ )); for ((i=0;i<2;i++)); do :; done; a=(1 2) ; echo $(date) `date` <(true) "$(echo   z)"; g() { :; }; true && false || echo no; cat <<-X; echo y
	t
	X
echo a>f 2>>f <f 3<>f &>f >&2 2>&1 <&0 3<&- >|f <<<"w" {fd}>f; sleep 1 & echo end
}
declare -f f; type f | head -2
h() ( a; b ); export -f h; QUOTING_STYLE=literal env | sed -n '/^BASH_FUNC_h%%/,/^}/p'
if true;then sleep 0.5;fi & { sleep 0.5;echo x>/dev/null; } & (sleep 0.5;true) & sleep 0.5|cat & echo "$(echo  a)" >/dev/null & x=1 sleep 0.5 & (( 1+1 )) & sleep 0.1; jobs; wait
trap 'echo "[$BASH_COMMAND]"' DEBUG; for i in 1 2;do :;done; case a in a) :;; esac; for (( k = 0 ; k < 1 ; k++ )); do :; done; (:;:); [[ -n x ]]; ((1+1)); trap - DEBUG
true & false & sleep 0.2; wait; jobs; jobs
sleep 1 & sleep 1 & sleep 1 & kill %3; sleep 0.2; jobs; jobs; kill %1 %2; wait
exec 4>&2 2>/dev/null # (bash's wait races on these two lines: what it says to stderr is not compared)
trap 'echo trapped' USR2; (sleep .2; kill -USR2 $$) & wait $!; echo "st=$?"; wait $! 2>/dev/null; trap - USR2 # (a second wait's status races in bash too)
: & p1=$!; : & p2=$!; sleep 0.1; wait $p2 2>/dev/null; kill %1; echo "k=$?"; wait
exec 2>&4 4>&-
sleep 2 & ( sleep 2 ) & ps -Ao pid,ppid,args | awk -v p=$$ '$2 == p && /sleep 2$/' | wc -l; kill %1 %2; wait
