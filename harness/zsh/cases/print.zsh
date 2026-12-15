print a b c
print -n x; print y
print -l a b c
print -r 'a\tb'
print 'a\tb'
print -- -n
print -N a b | od -c | head -2
print -f '%s=%d\n' a 1 b 2
print -o c a b
print -O c a b
print -
print -R -n zz; print
print 'x\c' y; print
print -u 2 to-stderr 2>/dev/null
print -v var hello; print -r -- $var
print -D $HOME/x
print -C 2 a b c dd e; print -aC2 a b c; print -rC3 x yyy z w
print -n "\e]133;C\e\\"; print X
print -n "a\\"; print Y
print "a\qb"
print "a\qb" "c\\d" "\-"; echo "a\qb"; print "\x" "\u" "\8"
