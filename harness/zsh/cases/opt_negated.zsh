# NO_EXEC, NO_UNSET, NO_GLOB are the options exec, unset and glob turned off; LOCAL_OPTIONS restores every option
print -l ${(ok)options} | grep '^no'
unsetopt glob; [[ -o noglob ]] && print noglob; print *.nothing; setopt glob
setopt no_unset; [[ -o unset ]] || print nounset; print $options[unset]; unsetopt no_unset; print "[$nope]"
f() { setopt localoptions noclobber bsdecho; print $options[clobber]; echo 'a\tb' }; f; print $options[clobber]; echo 'a\tb'
setopt bsd_echo; echo 'a\tb'; unsetopt bsd_echo
print before; setopt no_exec; print not-run
print not-run either
