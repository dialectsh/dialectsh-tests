# $? as compound commands start, and what they leave when they run nothing (POSIX suite cases bash passes)
f(){ return 4; }
false; . /dev/null; echo a$?
f; for i in x; do echo b$?; done
f; for i in; do :; done; echo c$?
f; for ((;0;)); do :; done; echo e$?
f; for ((i=0;i<1;i++)); do echo f$?; done
f; eval "echo n\$?"; f; eval ""; echo o$?; f; eval "#c"; echo o2$?
true; for i in $(exit 3) x; do echo q$?; done
# case: an empty arm fallen into leaves $? alone; the case's status is then 0
case x in x) false ;& y) ;& z) echo r$? ;; esac
case x in x) false ;& y) ;; esac; echo s$?
case x in x) (exit 3) ;& y) ;;& *) echo t$? ;; esac
# select: the menu again only after an empty line; end of input (or a last line with no newline) is status 1
printf '\n1\n\n2\n3\nx\n' | { select x in a b; do echo "[$x] $REPLY"; done; echo st$?; } 2>&1
f; select x in a; do echo u$?; break; done <<< 1 2>/dev/null
printf 2 | { select x in a b; do echo $x; done; echo v$?; } 2>/dev/null
# break and continue in a sourced file reach the loop around the source
d=${TMPDIR:-/tmp}/dsh-case-pstat.$$; echo 'continue; echo no' > $d
for i in 1 2; do . $d; echo no2; done; echo w; rm -f $d
# trap: a number first resets every signal named
trap 'echo bad' 0 1 2; trap 0 1 2; trap; echo x1
trap 'echo y' 1; trap 1 2 x 2>/dev/null; echo x$?; trap
# cd says what chdir said
cd /etc/passwd 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; cd /etc/passwd/y 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
# command -p looks in the standard PATH; what runs keeps the shell's PATH
(PATH=; command -pv sh; command -pV sh; command -p cat </dev/null; echo y$?; hash; command -p nosuchcmd 2>/dev/null; echo y$?)
(PATH=/nonex:$PATH; command -p env | grep '^PATH=/nonex' >/dev/null && echo kept)
# a relative PATH entry: command -V names the file from the directory; posix-mode type too
(cd /usr/lib && PATH=../bin && command -V ls && type ls && set -o posix && type ls)
# posix mode turns alias expansion on (and off again)
shopt expand_aliases; set -o posix; shopt expand_aliases; alias q=echo; eval 'q z'; set +o posix; shopt expand_aliases
# a NUL ends the text of $'...'
echo $'hello\0world'x $'a\x00b'$'c' $'q\000r' | od -c | sed 's/  */ /g'
