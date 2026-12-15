# caller: frames out of range, a bad operand, - options, no frame under stdin; mapfile -O wraps at 2^32 and
# refuses an origin past it; pwd: -L/-P the last counts, a bad option, a directory removed from under the shell
# (-P fails, the logical name is then forgotten, cd told); pushd/popd: -n anywhere, a - word, the stack listing's
# write error leaves status 0
D=${TMPDIR:-/tmp}/db8.$$; mkdir -p $D/real; cd $D
f() {
  caller 18446744073709551615; echo "rc=$?"
  caller 9223372036854775807; echo "rc=$?"
  caller -- -1; echo "rc=$?"
  caller -1; echo "rc=$?"; caller 1 2; echo "rc=$?"
}
f 2>&1
printf 'caller x; echo "a $?"; caller; echo "b $?"\n' | $BASH 2>&1
caller x 2>&1; echo "s $?"
for o in 4294967294 4294967295 4294967296 9223372036854775807 -1; do arr=(keep); mapfile -t -O $o arr <<< $'a\nb\nc' 2>&1; echo -n "rc=$? "; declare -p arr; done
ln -s real link; cd link
basename -- "$(pwd -LP)"; basename -- "$(pwd -PL)"; pwd -x 2>&1; echo "x $?"
mkdir -p $D/sub; cd $D/sub; rmdir $D/sub
echo "L: $(pwd -L | sed 's,.*/,,') $?"; pwd -P 2>&1; echo "P: $?"; pwd 2>&1; echo "plain $?"
cd / 2>&1; echo "cd $?"; pwd
cd /usr; pushd /tmp >/dev/full 2>&1; echo "pushd rc=$?"; popd >/dev/full 2>&1; echo "popd rc=$?"
pushd -n / -n >/dev/null; echo "pushd: $? $PWD"; dirs -l -p | tail -n 1
popd -n -n >/dev/null; echo "popd: $? $PWD"; dirs -p | wc -l | tr -d ' '
pushd -x 2>&1; echo "$?"; popd -x 2>&1; echo "$?"; popd - 2>&1; echo "$?"
rm -rf $D
