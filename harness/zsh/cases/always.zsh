{ print try; false } always { print finally }
print st=$?
f() { { print in-f; return 3 } always { print cleanup } }
f; print f=$?
{ print a } always { print b }
