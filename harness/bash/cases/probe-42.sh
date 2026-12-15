echo $(( 5 / 2 )) $(( -5 / 2 )) $(( -5 % 2 )) $(( 2 ** 62 )) $(( 1 << 63 )) $(( ~0 )) $(( !5 )) $(( 3 ^ 1 ))
x=5; echo $(( x += 2, x * 2 )) $x
echo $(( y = 3 )) $y; echo $(( z++ )) $z; unset z; echo $(( --z ))
a=(1 2 3); echo $(( a[1] + a[2] )) $(( ${#a[@]} * 2 ))
v="2+3"; echo $(( v * 2 )) $(( $v * 2 ))
r=r2; r2=7; echo $(( r + 1 ))
echo $(( 10 > 5 && 3 < 1 )) $(( 0 || 2 )) $(( 1 ? 2 : 3 ))
echo $(( 0x1F )) $(( 0X1f )) $(( 36#z )) $(( 64#_ )) $(( 2#1111 ))
echo $(( 1e3 )) 2>&1
(( 0 )); echo "z=$?"; (( 5 )); echo "nz=$?"
echo $(( 9223372036854775807 + 1 ))
(( i = 0 )); while (( i < 3 )); do (( i++ )); done; echo $i
for (( j = 0; j < 3; j++ )); do printf %s $j; done; echo
for ((;;)); do break; done; echo inf
echo $(( (1+2)*3 )) $(( - - 1)) $(( +-1 ))
e=""; echo $(( e + 1 ))
echo $(( 'a' )) 2>&1
let a=1+1 b=a*3; echo $a $b
echo $(( 7 % 0 )) 2>&1; echo after
