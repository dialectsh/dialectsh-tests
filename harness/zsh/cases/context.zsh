# $ZSH_EVAL_CONTEXT (toplevel, file, shfunc), $ZSH_SUBSHELL, numeric sorting (n)
print -r -- 'print $ZSH_EVAL_CONTEXT' > ec.zsh
print -r -- 'f() { print $ZSH_EVAL_CONTEXT }; f' >> ec.zsh
print -r -- '[[ $ZSH_EVAL_CONTEXT == *:file ]] && print sourced || print direct' >> ec.zsh
source ./ec.zsh
print $ZSH_EVAL_CONTEXT
g() { [[ $ZSH_EVAL_CONTEXT == *:file ]] && print sourced || print direct }; g
print $ZSH_SUBSHELL $(print $ZSH_SUBSHELL) $( (print $ZSH_SUBSHELL) )
b=(a17 b6 a6 b117 a117 b17 a06)
print ${(n)b}
print ${(On)b}
print ${(on)b}
