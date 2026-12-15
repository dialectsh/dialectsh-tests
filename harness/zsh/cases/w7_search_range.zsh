# W7-33, W7-34: search flags at either end of a range, and in an assignment subscript; [(1+1)] is arithmetic
a=(a b c b d)
for e in '${a[(r)b,-1]}' '${a[(R)b,-1]}' '${a[2,(r)d]}' '${a[(r)b,(R)b]}' '${a[(r)b,(i)d]}' '"${a[(r)zz,-1]}"' '${a[1,(r)zz]}' '${a[(r)b]}' '${a[(1+1)]}' '${a[(1+1),3]}'; do eval "print -r -- $e"; done
a[(r)b]=B; print $a; a[(R)b]=X; print $a; a[(r)zz]=Z; print $a; a[(i)c]=C; print $a; a[(r)a,(r)C]=(q); print $a
a[(1+1)]=two; print $a
s=hello; print ${s[(r)l,-1]}; s[(r)l]=L; print $s
