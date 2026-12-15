trap 'echo ERR $BASH_SUBSHELL' ERR
set -E
(false)
echo --
( (false) )
