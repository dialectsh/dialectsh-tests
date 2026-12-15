# W7-22: $status is $?
false; print -r -- $status ${status} "$status"; true; echo $status
f() { return 3 }; f; print ${#status} $((status+1))
