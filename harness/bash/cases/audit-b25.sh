# getopts keeps its place in
# a word while OPTIND is unassigned, OPTERR values, OPTARG unset keeping attributes, OPTIND and OPTERR reset at
# start, ? taking an argument; dirs +N overflow, pushd and popd with "" and --, CDPATH by logical names and with ~,
# ~ in PATH, cd - and CDPATH show the name used, ENOTDIR wording, DIRSTACK assigned; @A of locals and unset arrays,
# keys quoted after =~; an unset local passes the exported outer value; type -Pt and --long options, [[ word ]]
# written as -n, EXECIGNORE in type -a, unset PATH names in full
"$BASH" -c 'f() { getopts ab o; echo "$o $OPTIND"; }; f -ab; f -ab; f -ab
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- -ab; getopts ab o; set -- -cd; getopts abcd o; echo "$o $OPTIND"; OPTIND=1; getopts abcd o; echo "$o $OPTIND"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'getopts ab o -ab; getopts ab o; echo "$o $OPTIND $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for v in abc " 0" "" 00 0x; do OPTERR=$v; getopts a: o -a 2>&1 | sed '"'"'s/^[^:]*: //'"'"'; OPTIND=1; done; unset OPTERR; getopts a: o -a 2>&1 | sed '"'"'s/^[^:]*: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export OPTARG=1; getopts a o -a; declare -p OPTARG
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export OPTIND=2 OPTERR=0; "$BASH" -c '"'"'echo $OPTIND $OPTERR; getopts a o -z -a; echo "$o"'"'"' 2>&1 | sed '"'"'s/^[^:]*: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'getopts ":?:" o "-?value"; echo "$o ${OPTARG-u} $OPTIND $?"; OPTIND=1; getopts ":?" o "-?"; echo "$o ${OPTARG-u}"; OPTIND=1; getopts ":?:" o "-?" v; echo "$o ${OPTARG-u} $OPTIND"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /tmp; pushd -n /usr >/dev/null; dirs +9223372036854775808; echo $?; pushd ""; echo $?; pushd -n ""; echo $?; popd ""; echo $?; dirs; cd ""; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mkdir -p real/sub; ln -s real/sub ls1; d=$PWD; cd /etc; CDPATH=$d; cd ls1/../real | sed "s|$d|D|"; cd -P ls1/../real >/dev/null && echo ok
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /etc/passwd/missing/..; cd /nonexist/a/..
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/usr; CDPATH="~"; cd share; CDPATH="~root/x:/"; cd tmp
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; HOME=/usr; PATH="~/bin"; command -v sh; type sh; type -a ls | head -1; sh -c "echo run"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mkdir -p real2; ln -s real2 lk; d=$PWD; OLDPWD=$d/lk/..; cd - | sed "s|$d|D|"; OLDPWD=$d/lk; cd -P - | sed "s|$d|D|"; OLDPWD=.; cd -
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /tmp; pushd -n /usr >/dev/null; pushd -n /etc >/dev/null; DIRSTACK=([2]=/q /r); dirs; i=1; DIRSTACK[i]=/bin; DIRSTACK[1]+=/z; dirs; DIRSTACK=(/var /x /y /w); dirs
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /tmp; pushd -n -- +1 >/dev/null; dirs; pushd -n /usr >/dev/null; popd -- +1 >/dev/null; dirs
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'g(){ echo "${x@A}"; }; f(){ local x=ok; g; local -i y=1; echo "${y@A}"; local z; echo "[${z@A}]"; echo "${x@A}"; }; f; x=1; echo "${x@A}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset a; set -- "${a[@]@A}"; echo $#; set --; set -- "${@@A}"; echo $#; set -- "${*@A}"; echo $#; a=(ok); declare -n r=a; printf "%s\n" "${r[*]@A}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h=(["x=~y"]=v [a~]=1 ["~b"]=2 [c=]=3 ["p:~"]=6 [q:]=7); declare -p h; printf "<%s>\n" "${h[@]@K}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=G; f(){ local x; /usr/bin/printenv x; local -a y; }; f; g(){ local x=L; /usr/bin/printenv x; }; g; h(){ local -a x=(1); /usr/bin/printenv x; echo $?; }; h
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PATH=/bin; type -Pt echo cd; echo $?; type -tP ls; type -pt ls echo; type --all --type echo; type --path ls; type --force-path echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ [[ $x ]]; [[ ! $x ]]; [[ $x && ( $y ) ]]; [[ "a" ]]; }; declare -f f; trap '"'"'echo "$BASH_COMMAND"'"'"' DEBUG; [[ $x ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PATH=/bin; EXECIGNORE="/bin/sh"; type -ap sh; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /usr/bin; unset PATH; command -v sh; type sh; cd /; PATH=bin; command -V sh
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
