# file utilities as the GNU ones: cp -u keeps an equally old destination; du -b
# counts no directory size, -L counts a file once and a dangling link is an error; find -size rounds up in its
# units for every type, -P is accepted; ls writes a name's bytes in the C locale and a newline as ?; stat %N
# quotes only when a shell needs it; tar -t shows link targets only with -v and escapes names; md5sum -c skips
# and counts malformed lines
export LC_ALL=C
printf a > a; printf b > b; touch -d @0 a b; cp -u a b; cat b; touch -d @5 a; cp -u a b; cat b; echo
mkdir cu; printf c > cu/a; touch -d @0 a cu/a; cp -u a cu; cat cu/a; echo
mkdir d; printf x > d/a; ln d/a d/h; ln -s a d/s; mkdir d/e; du -ab d | sed 's|d/[ah]$|d/[ah]|' | sort; du -sb d
ln -s ../absent d/x; du -Lab d 2>&1 | sed 's|d/[ahs]$|d/[ahs]|' | sort; echo "du $?"; du -Lc d/a d/s; ln -s absent dl; du -L dl 2>&1; echo "du $?"
printf x > f; ln -s f l; mkdir dd; head -c 513 /dev/zero > g
for s in 1 -1 +0 1c 2c -2c +1c 1k 2 +1 1w 0 -1k; do printf '%s: ' "$s"; find f l g -size $s | tr '\n' ' '; echo; done
find -P f; find -P . -name f
touch "$(printf '\303\251')"; ls; ls -b; ls -q; ls -1N "$(printf '\303\251')"
ln -s 'a b' l1; touch 'x y' "q'r" 'p$q' "$(printf 'n\nl')" 'a=b' '#h' 'k~'
# (BASHDIFF_SKIP oldcore: coreutils before 9.12 quotes every name in stat %N and writes a newline as it is in ls; not
# compared there)
case " $BASHDIFF_SKIP " in *" oldcore "*) ;; *)
stat -c %N l l1 'x y' "q'r" 'p$q' "$(printf 'n\nl')" 'a=b' '#h' 'k~' "$(printf '\303\251')"
ls;; esac
ls -b; ls -1q
mkdir t; cd t; touch "$(printf 'a\nb')" 'c\d' "$(printf 'e\tf')" 'sp ace'; ln -s "$(printf 't\nx')" lk
tar cf ../ar.tar *; tar tf ../ar.tar; tar tvf ../ar.tar | sed 's/.*:[0-9][0-9] //'; cd ..
h=$(md5sum f | cut -c1-32); printf '%s  f\nzz  f\n' "$h" > s1; md5sum -c s1 2>&1; echo "md5 $?"
printf '%s  f\n%s  nofile\n' "$h" "$h" > s2; md5sum -c s2 2>&1; echo "md5 $?"
printf '00000000000000000000000000000000  f\n00000000000000000000000000000000  f\n' > s3; md5sum -c s3 2>&1; echo "md5 $?"
printf 'junk\n' > s4; md5sum -c s4 2>&1; echo "md5 $?"; printf '%s *f\n' "$h" | md5sum -c - 2>&1
sha256sum f > s5; sha256sum -c s5; printf '0000000000000000000000000000000000000000000000000000000000000000  f\n' > s6
sha256sum -c s6 2>&1; echo "sha $?"
rm -rf d ar.tar
