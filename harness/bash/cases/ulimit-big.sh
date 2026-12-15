# limits are unsigned: 2^63 and up are values, not unlimited; what overflows times the unit is out of range
"$BASH" -c 'ulimit -f $((1<<53)); ulimit -f; ulimit -Hf
ulimit -f $((1<<54)); echo $?; ulimit -f 99999999999999999999; echo $?
ulimit -t 18446744073709551614; echo $? $(ulimit -t); ulimit -Ht' 2>&1 | sed 's/^.*line [0-9]*: //'
