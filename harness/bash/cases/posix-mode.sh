# posix mode and builtin details (POSIX-suite cases GNU bash passes)
d=${TMPDIR:-/tmp}/dsh-case-pmode.$$; mkdir -p $d/one $d/two; cd $d
# trap: actions in plain single quotes; posix mode drops SIG; -l -p -P and bad options
trap 'echo 1
echo 2' INT; trap "a'b" TERM; trap; trap -p INT; trap -P INT; trap -x; echo st=$?; trap -P; echo st=$?; trap -pP INT; echo st=$?
trap -lp | head -1; trap - INT TERM
"$BASH" --posix -c 'trap x INT USR1; trap; type eval; command -V set; type cd'
# posix mode: a function may not be named as a special builtin; numeric errors of return and shift end the shell
"$BASH" --posix -c 'eval() { :; }; echo after' 2>&1 | sed 's/^[^:]*: line/line/'
"$BASH" --posix -c 'g(){ return ""; }; g; echo st=$?' 2>/dev/null; echo rc=$?
"$BASH" --posix -c 'shift x; echo st=$?' 2>/dev/null; echo rc=$?
# posix mode: set lists values in single quotes; redirection words are neither split nor globbed
"$BASH" --posix -c 'n=$'"'"'1\n2'"'"'; q="it'"'"'s"; e=$'"'"'\e'"'"'; set | grep -A1 "^[nqe]=" | od -c | sed "s/  */ /g"'
touch a.txt b.txt; "$BASH" --posix -c 'f="x y"; echo 1 > $f; echo 2 > *.txt; e=; echo 4 > $e; echo st=$?; ls' 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
rm -f a.txt b.txt 'x y' '*.txt'
# printf: blanks after a number are invalid; messages come before the output of their pass
printf "%d\n" " -123 " "12 " " 12" "1a" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
# read: a backslash-newline is removed with any delimiter; NUL bytes are dropped
printf "%s" "a b\\
c d" | { read -d ,; echo "[$REPLY]"; }
printf '.\001.\n.\000.\n\000\n' | while read s; do echo "${#s}"; done
# set: a lone + is passed over
(set +; echo "[$*]"; set - +; echo "[$*]"; set + -; echo "[$*]"; set -x + -v x y 2>/dev/null; echo "$- [$*]")
# hashing with relative PATH entries: the hashed file runs until hash -r; type shows it as ./DIR/NAME
echo 'echo two' > two/m; chmod +x two/m
(PATH="one:two:$PATH"; m; echo 'echo one' > one/m; chmod +x one/m; m; hash | sed 1d; type m; command -v m; hash -r; m)
rm -f one/m; cp two/m two/m5
(PATH="one:two:$PATH"; m5; mv two/m5 one/m5; m5; echo st=$?; shopt -s checkhash; m5; echo st=$?) 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
# a path that is not there, or not a file
(./nonex; echo st=$?; /etc/passwd/x; echo st=$?; /; echo st=$?) 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
# umask: options and symbolic modes
umask 0124; umask -rwx; echo st=$?; umask; umask a=,a=u; umask; umask 0124; umask u=g,g=o; umask; umask 0124; umask go+u; umask
umask 0124; umask a+X; umask; umask 0124; umask =; umask; umask 0124; umask a=r, 2>&1 | sed 's/^[^:]*: line [0-9]*: //' | od -c | sed -n 2p; umask 9; echo st=$?
umask 0124; umask ug=rw,o-w+x; umask; umask -S 022; umask -p; umask u=q; umask z=r; umask u=ug; umask; umask o=x,u=o; umask
# time: its command's failure is the pipeline's
(trap 'echo E' ERR; time false; time false | false; time ! true; echo end) 2>/dev/null
"$BASH" -c 'set -e; time false; echo no' 2>/dev/null; echo rc=$?
# xtrace: a command is shown, with its assignments expanded, before its redirections are made
(set -x; printf a > /dev/null 2> tr.txt; echo b 2>/dev/null; y=2 echo d 2>/dev/null; set +x) 2>&1; cat tr.txt
x=$(echo E >&2) true 2>/dev/null
# $\<newline>? on standard input; name=( ) in for and case words
printf 'echo $\\\n?\nx=5; echo $\\\nx\n' | "$BASH"
printf 'for x in a=(); do :; done\n' | "$BASH" 2>&1 | sed 's/^[^:]*: line/line/'
printf 'case a=() in esac\n' | "$BASH" 2>&1 | sed 's/^[^:]*: line/line/'
cd /; rm -rf $d
