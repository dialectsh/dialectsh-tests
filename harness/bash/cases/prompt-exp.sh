# prompt strings: \w and the like protected from the second expansion (\ $ ` "), which is that of double quotes;
# a text that does not parse said and shown as written; $'' in a ${ } word is text; dates by strftime; \# and \s
d=$(mktemp -d); cd "$d"; HOME=$d; x=XVAL
for s in 'a"b' '$x' 'a\' 'a\\b' 'a`b'; do mkdir -p "$s"; cd "$s"
  for p in '\w' '\W' '\\\w' '\\\W' '\134\W' '"\w"' '\w$x' "\\\\" '\\$x' '\\\\$x' '${u:-a\"b}' '${x/X/"a\"b"}'; do printf '%s|' "${p@P}"; done; echo; cd "$HOME"; done
for p in '${x:+"a} $x' '`echo unterminated $x' '$x ${' '${x $x' "\${u:-\$'a\\x41b'}" "\${y#\$'a'}"; do echo "[${p@P}]"; done 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
p='\D{%Y}|\D{%E}|\D{%-m}|\D{%^b}'; [[ ${p@P} == $(date +%Y)'|%E|'$(date +%-m)'|'$(date +%^b) ]] && echo dates
printf 'p="\\#"; echo ${p@P}\n\n# c\np="\\#"; echo ${p@P}\nif :; then\n echo ${p@P}\nfi\n' > s.sh; "$BASH" s.sh; "$BASH" -c 'p="\#"; echo ${p@P}
echo ${p@P}'
echo 'p="\s"; echo "${p@P}"' > s.sh; "$BASH" s.sh | sed 's/^dsh$/bash/'
x=1; PS4='+\W\$ $x> '; (set -x; :) 2>&1
cd /; rm -r "$d"
