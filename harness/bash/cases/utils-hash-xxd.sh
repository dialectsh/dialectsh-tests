# checksum lists and xxd as the GNU ones: an indented record is checked, a name with a newline or backslash is
# escaped and read back, a directory or unreadable entry never prints OK; xxd -i writes 0x00 for a zero byte
export LC_ALL=C
echo A > a; echo B > b
{ sha256sum a; sha256sum b | sed 's/^/  /'; } > m
echo CHANGED > b
sha256sum --status -c m; echo "indented $?"
mkdir data; sha256sum /dev/null | sed 's@/dev/null@data@' > l1
sha256sum -c l1 2>/dev/null; echo "dir $?"
echo KEEP > k; n=$'k\nmore'; cp k "$n"
sha256sum "$n" > l2; cut -c1 l2; cut -d' ' -f3- l2
sha256sum --status -c l2; echo "nl $?"
echo CHANGED > "$n"; sha256sum -c l2 >/dev/null; echo "nl changed $?"
m='back\slash'; cp k "$m"; sha256sum "$m" > l3; cut -c1 l3; sha256sum --status -c l3; echo "bs $?"
# (xxd -r reads a plain dump back; the -r -i round trip is broken in the xxd of Ubuntu 24.04)
printf 'A\0B\377' > z; xxd -p z | xxd -r -p | od -An -tx1; printf 'A\0B' | xxd -i
