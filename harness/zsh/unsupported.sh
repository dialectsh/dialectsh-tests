#!/bin/sh
# SPDX-License-Identifier: MIT
# t/zsh/unsupported.sh: what zsh script mode refuses, it refuses loudly. Each snippet must end with a non-zero status,
# say "not supported" (or a refusal of the same kind) on stderr, and must not run the line after it.
cd "$(dirname "$0")/../.." || exit 2
DSH=${ZSH_DSH:-$PWD/.tmp/frontends/dialectsh-zsh}
TMP=$(mktemp -d "${TMPDIR:-/tmp}/zsh-unsup.XXXXXX") || exit 2
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-$TMP/cache}
trap 'rm -rf "$TMP"' EXIT
pass=0; fail=0; failed=
check() { # name snippet
  ( ulimit -v 4000000; ulimit -u 2000; cd "$TMP" && timeout 60 "$DSH" -c "$2
print -r -- AFTER" > "$TMP/out" 2> "$TMP/err" < /dev/null ); st=$?
  if [ $st -ne 0 ] && grep -q "not supported" "$TMP/err" && ! grep -q AFTER "$TMP/out"; then pass=$((pass + 1))
  else fail=$((fail + 1)); failed="$failed $1"; fi
}
check zle 'zle -N foo'
check bindkey 'bindkey -e'
check compdef 'compdef _git git'
check compinit 'autoload -Uz compinit; compinit'
check zstyle "zstyle ':completion:*' menu select"
check vared 'x=1; vared x'
check print-P 'print -P %n'
check print-s 'print -s history'
check print-z 'print -z buffer'
check prompt-flag 'x=%n; print ${(%)x}'
check setopt-zle 'setopt zle'
check setopt-ksh-glob 'setopt kshglob'
check glob-flags 'setopt extendedglob; print -r -- (#b)C.TXT'
check glob-flag-l 'setopt extendedglob; [[ abc == (#l)ABC ]]'
check float-array 'typeset -aF f=(1.5)'
check exclusion-cond 'setopt extendedglob; [[ ab == a*~*c ]]'
check typeset-T 'typeset -T FOO foo'
check typeset-Z 'typeset -Z 5 n=3'
check alias-g "alias -g L='| less'"
check alias-s 'alias -s txt=cat'
check zmodload 'zmodload zsh/zpty || exit 3'
check zcompile 'zcompile x.zsh'
check sched 'sched +1 print hi'
check emulate-csh 'emulate csh'
check unknown-flag 'x=1; print ${(Y)x}'
check glob-qual 'print -r -- *(e:true:)'
check subscript-flag 'a=(1 2); print ${a[(b:2:)1]}'
check noglob 'noglob print *'
check ttyctl 'ttyctl -f'
check modifier-x 'x=a; print ${x:x}'
check history 'fc -l'
check rcquotes 'setopt rc_quotes'
check noaliases 'unsetopt aliases'
check bashcompinit 'autoload -Uz bashcompinit && bashcompinit'
# options not implemented are refused when set away from zsh's default, never accepted and ignored
check restricted 'setopt restricted'
check warncreateglobal 'setopt warn_create_global'
check noshortloops 'unsetopt short_loops'
check bashrematch 'setopt bash_rematch'
check singlecommand 'setopt single_command'
# on the command line too
checkargs() { # name args...
  n=$1; shift
  ( ulimit -v 4000000; ulimit -u 2000; cd "$TMP" && timeout 60 "$DSH" "$@" -c 'print -r -- AFTER' > "$TMP/out" 2> "$TMP/err" < /dev/null ); st=$?
  if [ $st -ne 0 ] && grep -q "not supported" "$TMP/err" && ! grep -q AFTER "$TMP/out"; then pass=$((pass + 1))
  else fail=$((fail + 1)); failed="$failed $n"; fi
}
checkargs restricted-long --restricted
checkargs restricted-r -r
checkargs restricted-o -o restricted
echo "zsh unsupported: $pass/$((pass + fail)) refused loudly${failed:+; not:$failed}"
[ $fail = 0 ]
