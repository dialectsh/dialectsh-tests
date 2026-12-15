# complete/compopt: names quoted for reading back, -D/-E/-I one in that order (names ignored with one), -p before -r, -r of none is fine, +oNAME; compgen -W closes an open quote, -F leaves no COMP_ variables or COMPREPLY
strip() { sed 's/^.*complete:/complete:/; s/^.*compopt:/compopt:/'; }
complete -p mycmd 2>&1 | strip; for flag in -D -E -I; do complete -p $flag 2>&1 | strip; compopt $flag -o nospace 2>&1 | strip; done
complete -r nonexistent; echo $?
complete -W token mycmd; complete -r mycmd; echo $?
complete -X '*.y' -W x 'a b'; complete -p 'a b'
complete -F '#fn' -W x '~'; complete -F a,b cmd1; complete -F fn 'a,b'
before=$(complete -p '~' cmd1 'a,b'); echo "$before"; complete -r; eval "$before"; after=$(complete -p '~' cmd1 'a,b'); [[ $before == "$after" ]] && echo "round-tripped"
complete -r
complete -D -W x; complete -W y cat; compopt -o nospace -D cat; echo "rc=$?"; complete -p -D; complete -p cat
complete -o nospace -o filenames -W x cmd; compopt +onospace -odirnames cmd; echo "rc=$?"; complete -p cmd
complete -r
complete -E -I -W x; complete -p; complete -r; complete -I -D -W y; complete -p; complete -r
complete -D -W d; complete -E -W e; complete -I -W i; compopt -I -E -o nospace; compopt -E -D -o filenames
for flag in -D -E -I; do complete -p $flag; done
complete -W x c; complete -pr c; echo "rc=$?"; complete -rp c; echo "rc=$?"; complete -p
compgen -W 'fo"o'; echo "rc=$?"; compgen -W 'fo"o bar' -- f; echo "rc=$?"; compgen -W "a 'b c"; echo "rc=$?"
word='fo"o\'; compgen -W "$word"; echo "rc=$?"; word='fo\'; compgen -W "$word"; echo "rc=$?"; word="fo'o\\"; compgen -W "$word"; echo "rc=$?"
COMP_LINE=user; COMP_TYPE=9; compgen -W x x >/dev/null; echo "[${COMP_LINE-unset}]"; f(){ :; }; compgen -F nofn x 2>/dev/null; echo "[${COMP_LINE-unset}]"; COMPREPLY=(k); compgen -F f x 2>/dev/null; echo "${COMPREPLY[@]-unset}"; f(){ local COMP_LINE=z; }; COMP_LINE=a; compgen -F f x 2>/dev/null; echo "[${COMP_LINE-unset}]"
g() { unset COMP_WORDS COMP_CWORD; COMP_WORDS=(n e w); COMP_CWORD=1; }; COMP_LINE=user; compgen -F g x 2>/dev/null; echo "[${COMP_LINE-unset}] [${COMP_WORDS[*]-unset}] [${COMP_CWORD-unset}]"
"$BASH" -c complete\ -r\ zz\;\ echo\ \$\?\;\ complete\ -r\ nonexistent\;\ echo\ \$\?\;\ complete\ -W\ a\ zz\;\ complete\ -r\ zz\;\ complete\ -r\ zz\;\ echo\ \$\? 2>&1 | sed "s,^[^ ]*: line,bash: line,"
"$BASH" -c complete\ -p\ x\;\ complete\ -r\ y\;\ echo\ \$\?\;\ complete\;\ complete\ -r\ q\;\ echo\ \$\? 2>&1 | sed "s,^[^ ]*: line,bash: line,"
