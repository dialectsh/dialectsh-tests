# floating point arithmetic, typeset -F/-E, float, printf's arithmetic arguments
print $(( 1.5 * 2 )) $(( 10 / 4 )) $(( 10 / 4.0 )) $(( 0.1 + 0.2 )) $(( 0.1 )) $(( 1/3. )) $(( 1e3 )) $(( 1e20 )) $(( 2.5e-3 ))
print $(( .5 + 1 )) $(( -1.5 )) $(( 7 % 2.5 )) $(( 2 ** 0.5 )) $(( 2.0 ** 3 )) $(( 1.5 < 2 )) $(( 3.0 == 3 )) $(( 1e300 * 1e300 )) $(( -1e300 * 1e300 ))
print $(( ~1.5 )) $(( 7.9 & 3 )) $(( 1.0/0 )) $(( 3.0 )) $(( -0.0 )) $(( 1.0 - 1 )) $(( 1e16 )) $(( 123456789.123 ))
x=1.5; (( x += 2 )); print $x; (( y = 10 / 4. )); print $y; typeset -p y
(( x++ )); print $x
z=3.7; print $(( z * 2 ))
(( n = 5 )); n=7+1; print $n; typeset -p n
typeset -i i1=3.99; print $i1
integer k=5; k+=1.5; print $k
a=(a b c); print $a[1.9]
(( 0.0 )) || print zero-false; (( 0.5 )) && print half-true
typeset -F 2 p=3.14159; print $p; typeset -p p
typeset -F q; q=2; print $q
float e=1234.5; print $e; typeset -p e
typeset -E 3 e3=1234.5; print $e3
typeset -F 2 t; t=1/3; print $t
typeset -F 3 u=2.5; (( u *= 2 )); print $u
f() { local -F 1 w=0.25; print $w }; f
typeset -F 2 big=1e20; print $big
typeset -F0 z0=2.5; print $z0
sum=0; for v in 0.30 1.25 2; do (( sum += v )); done; print $sum
printf '%.2f\n' $sum
printf '%d|%s|%.1f|%x\n' 1+2 x 1/4. 255
printf '%d\n' 3.9
w=4; printf '%d %.2f\n' 'w*2' w/3.
printf '%d %d\n' abc ''
printf '%.3f %d %5.2f|%-6d|\n' 1e3 "'A" 3.14159 42
printf '%e %g %i\n' 12345.678 0.0001 0x1f
print -f '%.1f\n' 2.25
