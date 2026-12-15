# utilities as GNU: realpath/readlink of missing paths; tar
# --strip-components skips short names (it overwrote a file) and strips hard-link targets, a socket is left out; find
# -regex/-iregex/-regextype, -writable, -xtype, a link it cannot read; xargs -I quoting, blanks, statuses 123/125;
# cp -L on a dangling link; touch -h creates nothing; chmod = keeps other classes' special bits; du -sa refused;
# base64/base32 refuse bad input; md5sum -b; seq padding and empty ranges; od -j past the end; hexdump -c and
# padding; grep on a directory is status 2; sed keeps the original when a write fails, and tells a failed stdout
export LC_ALL=C
realpath --relative-to=. missing/child 2>/dev/null; echo "realpath $?"; realpath -s missing/child | sed "s|^$PWD/||"
touch f; readlink -m f/child | sed "s|^$PWD/||"; readlink -f f/child; echo "readlink $?"
realpath -m f/child/x | sed "s|^$PWD/||"; realpath -e f/child 2>/dev/null; echo "realpath $?"
mkdir d out; printf new > d/a; printf old > out/a; tar -cf a.tar d/a; tar -xf a.tar --strip-components=2 -C out; cat out/a; echo
rm -rf d out a.tar; mkdir d out; printf x > d/a; ln d/a d/b; tar -cf a.tar d/a d/b; tar -xf a.tar --strip-components=1 -C out
echo "tar $?"; ls out; rm -rf d out a.tar
python3 -c 'import socket; socket.socket(socket.AF_UNIX).bind("s")'; tar -cf a.tar s; echo "tar $?"; tar -tf a.tar; rm -f s a.tar
mkdir -p t/sub; touch t/a.c t/b.h t/sub/C.C t/x.txt; ln -s a.c t/l; ln -s gone t/dl
find t -regex '.*\.[ch]' | sort; find t -iregex '.*\.c' | sort; find t -regex '.*\.\(c\|h\)' | sort
find t -regextype posix-extended -regex '.*/(a|b)\..' | sort; find t -regex 't/sub' ; find t -regex 'sub'; echo "find $?"
find t -writable -name '*.h' -print; find t -xtype f | sort; find t -xtype l; find t -type l | sort; find -L t -xtype l | sort
rm -rf t
printf '"a b"\n  c\\ d \n' | xargs -I{} printf '<%s>\n' {}; printf 'x\n"\n' | xargs -I{} printf '<%s>\n' {} 2>e; echo "xargs $?"; grep -o '^xargs: unmatched double quote' e; rm e
printf 'a\rb c\fd\n' | xargs printf '<%s>\n' | od -c | sed 's/  */ /g'
printf 'x\n' | xargs bash -c 'exit 126'; echo "xargs $?"; printf 'x\n' | xargs bash -c 'exit 127'; echo "xargs $?"
printf 'x\ny\n' | xargs -n1 bash -c 'exit 3'; echo "xargs $?"; printf 'x\n' | xargs bash -c 'kill -TERM $$'; echo "xargs $?"
printf 'x\n' | xargs ./nonexistent 2>/dev/null; echo "xargs $?"
printf 'x\n' | xargs -P2 bash -c 'kill -TERM $$'; echo "xargs $?"; printf 'x\ny\n' | xargs -P2 -n1 bash -c 'exit 127'; echo "xargs $?"
mkdir d; ln -s missing d/link; cp -RL d out; echo "cp $?"; ls out; rm -rf d out
touch -h -d @0 absent; echo "touch $?"; ls absent 2>/dev/null; touch -c -h absent; echo "touch $?"
for m in g=u o=u u=g g=r o=r a=r =r u=rwx o= go=u g+u; do for st in 7755 4755 2755 1755; do chmod $st f; chmod $m f
  printf '%s %s %s\n' $st $m "$(stat -c %a f)"; done; done
mkdir dd; chmod 2755 dd; chmod g=u dd; stat -c %a dd; chmod a=rx dd; stat -c %a dd; chmod u+w dd; rm -rf dd
du -sa f; echo "du $?"
# (BASHDIFF_SKIP oldcore: coreutils before 9.12 takes the short padding YQ=; not compared there)
b=YQ=; case " $BASHDIFF_SKIP " in *" oldcore "*) b=;; esac
for s in YQ YQ== YQ==YQ== $b Y YWJj 'YWJ!' 'YW Jj' 'YWJj=' ''; do printf '%s\n' "$s" | base64 -d; echo " base64 $?"; done
for s in ME MFRGG MFRGG=== MFRGGZDF ME====== 'M!' MEA; do printf '%s\n' "$s" | base32 -d; echo " base32 $?"; done
printf x > f; md5sum -b f; sha256sum -b f; md5sum f; printf y | md5sum -b
seq -w 1 0; seq -s , 1 0; seq -f %g 1 0; seq -s , 8 10; seq -w 8 10 | tr '\n' ' '; echo; seq -s : -w 9 11
: > e; od -j1 e; echo "od $?"; printf abc > g; od -j2 -c g; od -j5 g; echo "od $?"; od -j3 g; echo "od $?"
printf 'a\001\n\r\0\t\v\f\b\a\377 ~' | hexdump -c; printf 'abcdefghijklmnopq' | hexdump -c; hexdump -C e; printf abc | hexdump
printf abc | hexdump -b; printf abc | hexdump -C
mkdir gd; grep x gd; echo "grep $?"; grep -s x gd f; echo "grep $?"; printf 'x\n' > h; grep x h gd; echo "grep $?"; rmdir gd
head -c 3000 /dev/zero | tr '\0' a > big; cp big big0
( ulimit -f 1; trap '' XFSZ; sed -i s/a/b/ big ) 2>/dev/null; echo "sed $?"; cmp big big0 && echo kept; ls | grep -c '^sed'
printf x | sed '' > /dev/full 2>/dev/null; echo "sed $?"; rm -f big big0
