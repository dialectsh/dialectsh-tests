false
print $?
f() { return 7 }
f; print $?
( exit 4 ); print $?
print ${pipestatus-x}
exit 3
