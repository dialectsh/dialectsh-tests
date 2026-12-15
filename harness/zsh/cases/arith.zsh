a=(5 10 15)
print $(( a[1] + a[3] ))
(( a[2] = 99 ))
print $a
i=0
while (( i < 3 )); do (( i++ )); done
print $i
print $(( 7 / 2 )) $(( 2 ** 10 )) $(( 0x10 ))
(( x = 3, y = x * 2 ))
print $x $y
print $(( $#a * 2 ))
