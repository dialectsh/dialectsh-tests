# utilities follow the command's locale for what a character is: under C any byte matches . (GNU sed and grep;
# git's t4201 fuzzes its log this way); under a UTF-8 locale a byte that is no UTF-8 does not
printf 'ab\370\235cd\n' > u8
LC_ALL=C sed 's/^a.*/X/' u8 | od -An -c
LC_ALL=C grep -c '^a.*d$' u8
LC_ALL=C.UTF-8 sed 's/^a.*/X/' u8 | od -An -c
LC_ALL=C.UTF-8 grep -c '^a.*d$' u8
(export LC_ALL=C; printf 'a\370b\n' | tr -d 'a'; printf 'x\370y\n' | grep -o '.' | wc -l)
rm u8
