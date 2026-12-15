# awk counts characters in a UTF-8 locale (bytes in C); sort -f,
# -d, -i and key character positions, and uniq -s/-w, count characters there; cut -c takes an invalid byte as one
# character; mkdir -v reports on stdout; cmp says "char" in the POSIX locale; mktemp keeps a suffix after the X's
export LC_ALL=C.UTF-8
awk 'BEGIN{print length("é"), substr("é",1,1), split("é",a,""), toupper("é"), tolower("ÉA"), ("é" ~ /^.$/), index("éa","a"), match("xéy",/y/), RSTART}'
awk '{print length($0), substr($0,2,1)}' <<< 'aéb'
LC_ALL=C awk 'BEGIN{print length("é"), ("é" ~ /^.$/)}'
# (BASHDIFF_SKIP noi18n: a host sort, uniq and cut without the multibyte patch Fedora and openSUSE carry count bytes;
# not compared there)
case " $BASHDIFF_SKIP " in *" noi18n "*) ;; *)
printf 'é\nÉ\n' | sort -fu
printf 'ä\nÉ\n' | sort -f
printf 'a\né\n' | sort -d
printf 'a\né\n' | sort -i
printf 'éa\nab\n' | sort -k1.2
printf 'éab\naba\n' | sort -k1.2,1.2
printf 'éa\nab\n' | LC_ALL=C sort -k1.2
printf 'é\nÉ\n' | uniq -w 1
printf 'é\nÉ\n' | uniq -s 1
printf 'xé\nxÉ\nyé\n' | uniq -c -w 2
printf '\377a\n' > f; cut -c 1 f | od -An -tx1; cut -c 2 f; cut -c 1-2 f | od -An -tx1; rm f
printf 'aé\377b\n' | cut -c 3 | od -An -tx1;; esac
mkdir -v d 2>/dev/null; mkdir -pv d/e/f 2>/dev/null; rm -r d
printf a > a; printf b > b
LC_ALL=C cmp a b; LC_ALL=POSIX cmp a b; cmp a b; rm a b
n=$(mktemp XXXXXX.tmp) && case $n in ??????.tmp) [ -f "$n" ] && echo "file .tmp";; esac; rm -f "$n"
d=$(TMPDIR=$PWD mktemp --directory --suffix=.aptlc) && case $d in "$PWD"/tmp.??????????.aptlc) [ -d "$d" ] && echo "dir .aptlc";; esac; rmdir "$d"
d=$(mktemp -d -p "$PWD" --suffix=x a.XXXX) && case $d in "$PWD"/a.????x) echo "dir x";; esac; rmdir "$d"
export LC_ALL=C
mktemp --suffix=.x foo.XXX.y; echo "st=$?"
mktemp foo; echo "st=$?"
mktemp XXX.tmp/a; echo "st=$?"
mktemp -u aXX; echo "st=$?"
