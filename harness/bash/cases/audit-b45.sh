# the menu in columns as COLUMNS allows (tabs then
# blanks, numbers right-aligned, items measured as they show), shown again only while REPLY is set and empty, the
# header traced before the words, a readonly name ending the loop, PIPESTATUS kept on no words and at the end of
# input, a read error told without read's name, name=( ) in a for or select header refused, ! break 0 status 0
"$BASH" -c 'PS3='"'"'>'"'"'; select x in {1..10}; do break; done <<<1 2>&1 | od -c | sed -n 1,3p
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS3='"'"'>'"'"'; COLUMNS=20; select x in a b c d e; do break; done <<<1 2>&1 | od -c | sed -n 1,3p
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS3='"'"'>'"'"'; COLUMNS=60; select x in {1..120}; do break; done <<<1 2>&1 | sed -n '"'"'1p;20p'"'"' | od -c | sed -n 1,8p
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS3='"'"'>'"'"'; select x in aaaa b c d e f g {1..20} $'"'"'a\tb'"'"'; do break; done <<<1 2>&1 | od -c | sed -n 1,12p
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS3='"'"'>'"'"'; COLUMNS=0; select x in {1..12}; do break; done <<<1 2>&1 | od -c | sed -n 1,4p
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS3='"'"'>'"'"'; select x in a; do unset REPLY; done <<<1 2>&1; echo; select x in a; do REPLY=; done <<<1 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PS4=+; set -x; select x in $(echo a); do break; done <<<1 2>&1; set +x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly x; select x in a; do :; done <<<1 2>&1; echo "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; select x in; do :; done; echo "$? ${PIPESTATUS[*]}"; true | false; select x in a; do :; done </dev/null 2>/dev/null; echo "$? ${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'select x in a; do :; done <&- 2>&1 | sed '"'"'s/^[^:]*: line [0-9]*: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ eval '"'"'for x=(a); do :; done'"'"'; eval '"'"'select x=(a); do :; done'"'"'; echo $?; } 2>&1 | sed '"'"'s/^.*eval: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in a b; do echo $x; ! break 0; done 2>/dev/null; echo $?; for x in a b; do ! continue 0; done 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
