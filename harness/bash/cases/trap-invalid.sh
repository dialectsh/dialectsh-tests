# trap: an invalid signal among the operands is reported (status 1), the others are still set or reset
"$BASH" -c $'trap \'echo x\' INT BOGUS USR1; echo "set: $?"\ntrap -p INT USR1\ntrap - BOGUS INT; echo "reset: $?"\ntrap -p INT USR1\ntrap 2 BOGUS USR1; echo $?; trap -p\ntrap \'echo y\' EXIT --; echo "exit: $?"' 2>&1 | sed "s,^[^ ]*: line,bash: line,"
