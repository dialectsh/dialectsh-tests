# W7-28: always sees the try block status, a return too; TRY_BLOCK_ERROR
f(){ { return 7; } always { print a $?; }; print notreached; }; f; print r $?
{ false; } always { print b $? $TRY_BLOCK_ERROR; }
print after $?
