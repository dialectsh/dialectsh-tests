# IFS whitespace takes \r \v \f too (splitting, read); with PATH unset a command in the working directory runs by its name,
# and unset PATH empties the hash table; a usage error in a simple pipeline stage or a command substitution ends it
# with status 1; return with too many arguments outside a function
SH=$BASH
for c in $'\r' $'\v' $'\f' $'\t'; do IFS="$c"; v="a${c}b${c}${c}c${c}"; set -- $v; echo "count=$#"; read -r a b d <<< "${c}p${c}${c}q"; echo "[$a][$b][$d]"; done
IFS=$' \r'; v=$'a \r b'; set -- $v; echo "$#"; unset IFS
D=${TMPDIR:-/tmp}/ps.$$; mkdir -p $D; cd $D; printf '#!/bin/sh\necho "0=$0"\n' > prog; chmod +x prog
(unset PATH; prog; hash; hash -t prog); (PATH=; prog); cd /; rm -r $D
for body in 'exit 1 2' 'shift 1 2' 'return 1 2' 'echo ${u:?x}'; do
  printf '%s\n' "true | $body; echo \"s \${PIPESTATUS[1]}\"; true | { $body; echo in; }; echo \"g \${PIPESTATUS[1]}\"; x=\$($body; echo in); echo \"c \$? \$x\"; f() { $body; echo inf; }; true | f; echo \"f \${PIPESTATUS[1]}\"" > ${TMPDIR:-/tmp}/ex.$$.sh
  "$SH" ${TMPDIR:-/tmp}/ex.$$.sh 2>&1 | sed 's,^[^:]*: line,line,'; echo "rc=${PIPESTATUS[0]}"; done
for t in 'return 1 2; echo "t $?"' 'true | exit 1 2; echo "a $?"' 'set -o posix; true | exit 1 2; echo "a $?"'; do echo "$t" > ${TMPDIR:-/tmp}/ex.$$.sh; "$SH" ${TMPDIR:-/tmp}/ex.$$.sh 2>&1 | sed 's,^[^:]*: line,line,'; echo "rc=${PIPESTATUS[0]}"; "$SH" -c "$t" 2>&1 | sed 's,^[^:]*: line,line,'; echo "rc=${PIPESTATUS[0]}"; done
rm ${TMPDIR:-/tmp}/ex.$$.sh
