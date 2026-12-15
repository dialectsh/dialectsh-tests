# a $( ) in a default word reads its own quotes
# again; a $( ) in a case word, for or select list or for (( )) header is not tested, a set -e it runs ends it; a
# pipeline stage's $( ) has the ERR trap under set -E
"$BASH" -c 'name=log; echo "$(echo "${unused:-$(echo "$name"_file)}")"; b=1; b_=2; echo "${x:-"$b"_}" "${x:-$(echo "$b"_)}" "${x:-`echo "$b"_`}" "${x:-"${y:-"$b"_}"}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case $(set -e; false; echo ran) in ran) echo ran;; *) echo stopped;; esac || :; ! case $(set -e; false; echo ran) in ran) echo ran;; *) echo stopped;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in $(set -e; false; echo ran); do echo $x; done || :; (( $(set -e; false; echo 1) )) || echo stopped; select x in $(set -e; false; echo ran); do break; done </dev/null || :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ case $(set -e; false; echo ran) in ran) echo ran;; *) echo stopped;; esac; }; f || :; echo "<$(set -e; false; echo ran)>" || :; x=$(set -e; false; echo ran) || :; echo "<$x>"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for ((i=$(set -e; false; echo 0); i<1; i++)); do echo body; done || :; for ((i=0; i<$(echo 2); i++)); do echo $i; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -E; trap '"'"'echo err'"'"' ERR; : | printf '"'"'<%s>\n'"'"' "$(false)"; : | false; echo st=$?; false | :; echo st=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
