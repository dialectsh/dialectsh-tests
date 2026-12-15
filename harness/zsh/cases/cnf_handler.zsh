# command_not_found_handler runs in a subshell; its status is the command's
command_not_found_handler() { v=set; print -r -- "h:$1:$#"; return 3 }
nosuchcmd1 a b; print st=$? v=$v
x=$(nosuchcmd3 q); print "[$x]"
unfunction command_not_found_handler; nosuchcmd2 2>/dev/null; print st=$?
