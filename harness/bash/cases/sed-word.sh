# sed: GNU's word escapes in BRE and ERE (\b was a backspace, so probe 2's task 270 never matched), and the ones that
# look at the character before a later s///g match
printf 'ch1.md xch2.md ch3.md\n' > in
sed -E 's/\bch([0-9])\.md/ch0\1.md/g' in
sed 's/\bch\([0-9]\)\.md/ch0\1.md/g' in
sed -E 's/\Bch/CH/g' in
echo 'foo bar boo' | sed 's/\Bo/Q/g'
echo 'foo bar boo' | sed -E 's/o\b/Q/g'
echo 'foo bar boo' | sed 's/\<b/X/g; s/o\>/Y/g'
echo 'foo bar boo' | sed -E 's/\w+/W/2; s/\s/_/g'
echo 'a.b c,d' | sed -E 's/\W/-/g'
echo 'a b' | sed 's/\S/x/g'
echo 'aaa' | sed 's/\ba/X/g'
echo 'one two three' | sed -E 's/\b/|/g'
echo 'one two' | sed 's/\>/!/g'
echo 'x' | sed 's/^/>/g; s/x/a\by/'
echo 'a.b' | sed 'y/\b./X-/'
echo 'abc abc' | sed -n '/\babc\b/p'
echo 'xabc' | sed -n '/\babc/p'; echo "status $?"
echo | sed 'a x\by'
printf 'one\ntwo\n' | sed -E 'N; s/\bt/T/g'
echo 'aq\' | sed 'y/\q/X/'
echo 'a\b' | sed 'y/\\/X/'
echo 'a/b' | sed 'y/\//X/'
# an empty c\ or i\ at the end of the script writes nothing (c still deletes), as a\
printf '1\n2\n3\n' | sed '2c\'; echo "c $?"; printf '1\n2\n3\n' | sed '2i\'; echo "i $?"; printf '1\n2\n3\n' | sed '2,3c\'; echo "c2 $?"
