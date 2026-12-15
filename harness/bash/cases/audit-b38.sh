
# exported SHELLOPTS in export -p, imported after the command line's options and not under -p, declare +x and +r,
# readonly to prefix assignments, array assignments and element unsets; POSIXLY_CORRECT given y when declared;
# BASHOPTS does not pass login_shell; -v off in $( ) and <( ); local - keeps ignoreeof and interactive-comments;
# SHELLOPTS lists xtrace in PS4; exec in ( ) keeps SHLVL; SHLVL's bounds; BASH_SUBSHELL of what a pipeline stage
# runs and of coproc ( ); the environment's values of the shell's own variables dropped; $_ after declare's array
# values, break and continue, source, and a failed redirection of no command; $! of a forked command's
# redirection; ${!_@}
"$BASH" -c 'export SHELLOPTS; export -p | grep '"'"' SHELLOPTS='"'"'; set -f; declare +x SHELLOPTS; "$BASH" -c '"'"'echo "$-"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -f; shopt -s nullglob; export SHELLOPTS BASHOPTS; "$BASH" +f +O nullglob -c '"'"'echo "$-"; shopt -p nullglob'"'"'; "$BASH" -p -c '"'"'echo "$-"; shopt -p nullglob'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare +r SHELLOPTS; echo "$?"; SHELLOPTS=noglob true; echo $?; BASHOPTS=(x); echo $?; unset '"'"'SHELLOPTS[0]'"'"'; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -x POSIXLY_CORRECT; set -o posix; declare -p POSIXLY_CORRECT; set +o posix; declare -i POSIXLY_CORRECT; set -o posix; declare -p POSIXLY_CORRECT
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" --noprofile -lc '"'"'export BASHOPTS; "$BASH" -c "shopt -p login_shell"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -v; echo "$(echo "$-")"; cat <(echo "$-"); (echo "$-")
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local -; set +o interactive-comments; set -o ignoreeof; }; f; set +o | grep -E '"'"' (ignoreeof|interactive-comments)$'"'"'; ignoreeof=1; set +o ignoreeof; set -o | grep '"'"'^ignoreeof'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS4='"'"'[$- $SHELLOPTS] '"'"'; set -x; :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export SHLVL=7; ( echo $(exec /usr/bin/printenv SHLVL) ); echo $( (exec /usr/bin/printenv SHLVL) ); ( exec /usr/bin/printenv SHLVL | cat ); (exec /usr/bin/printenv SHLVL); echo $(exec /usr/bin/printenv SHLVL)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for v in 998 999 -5 x 2147483647 '"'"' 4'"'"'; do env SHLVL="$v" "$BASH" -c '"'"'echo $SHLVL'"'"'; done 2>&1 | sed '"'"'s/^[^:]*: //'"'"'; SHLVL=1001; exec /usr/bin/printenv SHLVL
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ echo "$BASH_SUBSHELL"; }; : | eval '"'"'echo "$BASH_SUBSHELL"'"'"'; : | echo "$(f)"; : | cat <(f); : | trap '"'"'echo "$BASH_SUBSHELL"'"'"' EXIT; f(){ echo "$1"; }; : | f "$BASH_SUBSHELL"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'coproc P (echo "$BASH_SUBSHELL" >&2); wait; coproc { echo "$BASH_SUBSHELL" >&2; }; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for v in BASH_SUBSHELL BASHPID LINENO BASH_COMMAND; do env $v=42 "$BASH" -c "echo \"\${$v}\" | tr -c '"'"'\n'"'"' 1 | tr -s 1"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -a v=(x); echo "$_"; [[ $_ == v ]]; echo $?; f(){ local a=(1 2); echo "$_"; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in a; do : seed; break; done; echo "$_"; for x in a; do : seed; continue; done; echo "$_"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'[[ yes ]]; echo "[$_]"\n'"'"' > us2.sh; : seed; . ./us2.sh arg; echo "$_"; rm us2.sh
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo "<$_>"; : handler'"'"' ERR; : seed; 2>/dev/null >/; echo "<$_>"; trap - ERR; : seed; >"$_"; ls seed && rm seed
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c ': & p=$!; cat < <(:); [ "$!" = "$p" ]; echo $?; : < <(:); [ "$!" = "$p" ]; echo $?; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '_x=1; : seed; echo "${!_*}"; unset _; echo "${!_@}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
