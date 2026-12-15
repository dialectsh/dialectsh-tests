# alias: zsh listing and quoting, -L, a missing name, / in names
alias ll="ls -l" gg=foo x=y; alias; alias ll; alias -L ll; alias -r | head -1
alias nope; echo $?; alias -L; alias -- -x=1; alias a=b; unalias a; alias a; echo $?
alias bin/rake="echo r"; alias bin/rake
