# SPDX-License-Identifier: MIT
# Leave more than one input buffer for xargs to assign after the first workers start.
seq -f '%07g' 20000 >jobs
for p in 1 2; do
  echo start >log
  xargs -P "$p" -n1000 sh -c 'echo "$#"; cat >>log' _ <jobs >counts
  echo "status=$? log=$(wc -l <log)"
  awk '{n+=$1} END{print "assigned",n}' counts
done
# A separate argument file leaves stdin for the command.
echo job >args
echo payload | xargs -P2 -a args sh -c 'echo "$1"; cat' _
# An explicit exit 130 must leave the remaining jobs runnable.
echo 1 2 3 4 5 | xargs -P2 -n1 sh -c 'echo "$1"; exit 130' _ >out
echo "status=$?"
sort out
rm out
