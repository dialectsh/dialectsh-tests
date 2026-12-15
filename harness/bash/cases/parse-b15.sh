# parser: quotes in (( )) and for (( )), ; and & in a =~ group, the error after =~, CR as a character, <\ newline (,
# a quoted coproc name, a quoted function name refused when it runs, a backquoted body parsed when it runs, an
# unexpected token in $( ) (fatal: 127 under -c), case a=(), for x { }; jobs: ambiguous specs, jobs -n/-x,
# disown NAME, wait -p into an element, coproc keeps an indexed array; globs: GLOBIGNORE as a pathname and with
# nocaseglob, [:word:] [:ascii:], globstar slash and duplicates, extglob dot alternatives and split operators
T=$(mktemp -d) || exit 1; trap 'rm -rf "$T"' EXIT; mkdir "$T/gd2" "$T/gd2/d"; (cd "$T/gd2" && touch parse.lua d/parse.lua d/brace.lua .hid .other)
cd "$T" || exit 1
export T
"$BASH" -c 'declare -A a; ((a[")"]=7)); printf '"'"'<%s>\n'"'"' "${a['"'"')'"'"']-unset}"' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ '"'"';'"'"' =~ (;) ]]; echo $?; [[ '"'"'a&b'"'"' =~ (a&b) ]]; echo $?; [[ '"'"'a;b'"'"' =~ a(;)b ]]; echo $?' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ a =~ & ]]' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ a =~ ) ]]' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'coproc '"'"'P'"'"' { exit 7; }; wait "$!"; echo $?' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; for ((a['"'"';'"'"']=0; a['"'"';'"'"']<1; a['"'"';'"'"']++)); do echo ok; done; for ((i="0"; i<1; i++)); do echo q; done' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'v=abc; echo "${v@\\\nU}"\n'"'"' > $T/f1; "$BASH" $T/f1' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case a= in a=()) echo matched;; esac' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(;;)' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(fi); echo no' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo $(case a in a) ;; ;; esac)' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x { :; }; echo ok' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'select x { :; }' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in a; { echo $x; }; printf '"'"'for x\n{ echo $x; }\n'"'"' > $T/f2; "$BASH" $T/f2 p q' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval "'"'"'f'"'"'() { :; }"; echo "st=$?"; eval '"'"'f'"'"'; echo $?' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c ': `if`; echo "st=$?"; x=`;;`; echo "st=$?"; echo next' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'cat <\\\n(printf "ok\\n")\n'"'"' > $T/f3; "$BASH" $T/f3' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'a\r\n'"'"' > $T/cr.sh; printf '"'"'printf "<%%s>\\n" \r\n'"'"' >> $T/cr.sh; "$BASH" $T/cr.sh 2>/dev/null | od -c | head -2' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'show() { if [[ $1 =~ ^[0-9]+$ ]]; then echo pid; else echo "$1"; fi; }; sleep .1 & jobs -x show %1; echo "rc=$?"; jobs -x show %9; echo $?; wait' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'sleep .3 & jobs -n; jobs -n; echo -; jobs -n; kill %1; wait' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'who=(keep old); (sleep .1; exit 7) & p=$!; wait -p '"'"'who[1]'"'"' "$p"; echo "wait=$? first=${who[0]} matches=$((who[1] == p))"; wait -p 1x; echo $?' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'sleep .2 & sleep .2 & kill %sl; echo k$?; kill %?ee; echo k$?; jobs %sl; echo j$?; wait %sl; echo w$?; disown %sl; echo d$?; wait' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'sleep .2 & disown sleep; echo "disown=$?"; jobs; disown foo; echo $?; wait' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -ax P=([5]=keep); coproc P { sleep .1; }; echo "spare=${P[5]-unset} ${#P[@]}"; declare -p P | cut -c1-12; wait; declare -A Q=([k]=v); coproc Q { :; }; declare -p Q | cut -c1-12; wait' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd $T/gd2 && GLOBIGNORE='"'"'*.lua'"'"'; echo d/parse.lu?; GLOBIGNORE=PARSE.LUA; shopt -s nocaseglob; echo parse.lu?; shopt -u nocaseglob; shopt -s nocasematch; echo parse.lu?' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd $T/gd2 && shopt -s globstar; echo **/**/brace.lua; set -- d*/**; echo "$1"; set -- d/**; echo "$1"' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case _ in [[:word:]]) echo word;; esac; [[ '"'"']'"'"' == [[:ascii:]] ]] && echo ascii; [[ é == [[:ascii:]] ]] || echo notascii; [[ x == [![:word:]] ]] || echo w2' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd $T/gd2 && shopt -s extglob; p='"'"'@(.hid|.other)'"'"'; echo $p; op=@; rest='"'"'(parse).lua'"'"'; echo $op$rest; q='"'"'!(.hid)'"'"'; echo $q' 2>&1 | sed "s/^[^:]*: \(-c: \|command substitution: \)\{0,1\}line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
