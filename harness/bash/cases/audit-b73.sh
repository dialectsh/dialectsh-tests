# env finds its command with the PATH it is
# given, as the calling shell looks (on PATH), with execvp's /bin:/usr/bin when there is none; a shell started with
# no environment sets a default PATH (its exact value is the build's: distributions patch it)
"$BASH" -c 'env -i PATH=/usr/sbin sysctl -n kernel.ostype; env PATH=/usr/sbin sysctl -n kernel.ostype; env -i PATH=/no/such env >/dev/null 2>&1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'env -i PATH=/no/such true; echo $?; env -i true; echo $?; env -i ls / >/dev/null; echo $?; env -i PATH=/usr/bin printenv PATH
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'env -u PATH ls / >/dev/null; echo $?; env -u PATH printenv PATH; echo $?; env -i printenv; echo $?; env -i "$BASH" -c "case \$PATH in */usr/bin:*) echo default-path;; *) echo \$PATH;; esac"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
