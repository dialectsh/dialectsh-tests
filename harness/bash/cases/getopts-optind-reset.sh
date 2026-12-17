# OPTIND below 1 or not a number restarts getopts; OPTIND keeps its attributes and a readonly one is told and stays
getopts a o -a; declare -p OPTIND
(OPTIND=0; getopts a o -a; declare -p OPTIND)
(export OPTIND=1; getopts a o -a; declare -p OPTIND)
(export OPTIND=0; getopts a o -a; declare -p OPTIND)
(readonly OPTIND=1; getopts a o -a; echo rc=$? $OPTIND $o)
(readonly OPTIND=0; getopts a o -a; echo rc=$? $OPTIND $o)
(readonly OPTIND=x; getopts a o -a; echo rc=$? $OPTIND $o)
(OPTIND=x; getopts ab o -a -b; echo rc=$? $OPTIND $o; getopts ab o -a -b; echo rc=$? $OPTIND $o)
(getopts ab o -ab; echo $OPTIND $o; OPTIND=0; getopts ab o -ab; echo $OPTIND $o; getopts ab o -ab; echo $OPTIND $o)
(getopts ab o -ab; OPTIND=-3; getopts ab o -ab; echo $OPTIND $o)
(declare -i OPTIND=0; getopts a o -a; declare -p OPTIND)
f() { local OPTIND=0; getopts a o -a; declare -p OPTIND; }; f
# a readonly OPTIND is told at each call, but getopts goes on from the place it reached and the loop ends
(set -- -a -b; readonly OPTIND; for i in 1 2 3; do getopts ab x; echo "$?:$x:$OPTIND"; done)
(set -- -ab -c; readonly OPTIND; for i in 1 2 3 4; do getopts abc x; echo "$?:$x:$OPTIND"; done)
(set -- -a -b; readonly OPTIND; n=0; while getopts ab o 2>/dev/null && [ $n -lt 9 ]; do n=$((n+1)); done; echo n=$n)
# without its integer attribute OPTIND is read by its leading whole number
for v in 2foo ' 2' +2 2.5 0x2 foo -1 02 3x '2 3' '' 0; do (unset OPTIND; set -- -a -b -c; OPTIND=$v; getopts abc o; echo "[$v] $o $OPTIND"); done
# an unset readonly OPTIND: the place reached is kept although OPTIND holds no value, so the loop ends
(unset OPTIND; readonly OPTIND; set -- -a -b; for i in 1 2 3; do getopts ab o 2>/dev/null; echo "$?:$o"; done)
(unset OPTIND; readonly OPTIND; set -- -a -b; n=0; while getopts ab o 2>/dev/null && [ $n -lt 9 ]; do n=$((n+1)); done; echo n=$n)
# OPTIND is a C int: past 64 bits strtol's bound, then the low 32 bits (2147483648 is negative and restarts)
for v in 2147483647 2147483648 4294967297 4294967298 99999999999999999999999 -99999999999999999999 -4294967295; do (unset OPTIND; set -- -a -b; OPTIND=$v; getopts ab o; echo "[$v] $? $o $OPTIND"); done
(set -- -a -b; OPTIND=99999999999999999999999; getopts ab o; echo "$? $o $OPTIND")
# not a number reads as 0: the parse starts again, also inside a word
(set -- -abc -d; getopts abcd o; OPTIND=x; getopts abcd o; echo "$o $OPTIND"; getopts abcd o; echo "$o $OPTIND")
