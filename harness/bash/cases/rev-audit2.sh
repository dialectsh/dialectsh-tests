f(){ local -; set +h; echo "${!missing}"; }; eval 'f'; shopt -oq hashall; echo "h=$?"
(f(){ trap 'echo ret; exit 7' RETURN; }; f; echo after); echo "st=$?"
(trap 'echo ret' RETURN; . /dev/stdin <<< 'exit 7'); echo "st=$?"
(PS4='$(exit 7)+ '; set -x; a=$(exit 3); echo "$?") 2>/dev/null
(BASH_XTRACEFD=1; set -x; echo hi) 2>/dev/null
