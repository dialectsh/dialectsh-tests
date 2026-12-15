# dirs/pushd/popd, hash, enable, type -a, umask -p, caller at the top, and the interactive-only builtins in a script
caller; echo "caller st=$?"
d=${TMPDIR:-/tmp}/dsh-case-dirs; rm -rf "$d"; mkdir -p "$d" && cd "$d" && mkdir a b c && d=$(pwd) || exit
HOME=$d
pushd a; pushd ../b; dirs; dirs -l; dirs -p; dirs -v; dirs -lv; dirs +1; dirs -0; dirs -v -1
pushd +1; pushd -0; pushd; popd +1; popd -0; dirs
pushd -n "$d/c"; dirs; popd -n; dirs; popd; dirs; popd; echo "st=$?"; pushd; echo "st=$?"
pushd +1; echo "st=$?"; dirs +3; echo "st=$?"; pushd "$d/a" >/dev/null; dirs +3; echo "st=$?"; pushd +4; echo "st=$?"
popd +4; echo "st=$?"; pushd /nonexistent; echo "st=$?"; dirs -x; echo "st=$?"; dirs x; echo "st=$?"
dirs -c; dirs
cd "$d"
hash; hash -l; hash ls; hash; hash -t ls; hash -t ls ls; hash -t cat; echo "st=$?"
ls >/dev/null; ls >/dev/null; cat </dev/null; hash
type ls; command -v ls; command -V ls; type -t ls; type -p ls; type -P ls
x=$(head </dev/null); (tail </dev/null); hash
hash -p /bin/true zz; zz; echo "st=$?"; type zz; hash -l; hash -t zz
hash -d zz; hash -d zz; echo "st=$?"; hash echo; echo "st=$?"; f(){ :; }; hash f; echo "st=$?"; hash nosuchcmd; echo "st=$?"
hash ./x /bin/ls; echo "st=$?"; hash -Q; echo "st=$?"; hash -d; echo "st=$?"
PATH=$PATH; hash; hash cat; hash -r; hash
for c in ls cat cp mv rm sed awk grep head tail sort uniq wc tr cut env date id tee; do hash $c; done; hash | sed 1d | awk '{print $2}' | xargs -n1 basename | tr '\n' ' '; echo
set +h; hash; echo "st=$?"; set -h
enable -n echo test; enable -n; enable -a | grep -c .; enable | grep -c .; enable -s; enable -sn; type echo; type -t test
# (no `builtin echo` while echo is disabled: bash built with DISABLED_BUILTINS, as openSUSE's is, runs it; upstream's
# default build and ours say "not a shell builtin")
echo hi; enable echo test; echo hi3
enable nosuch; echo "st=$?"; enable -n f; echo "st=$?"; enable -d echo; echo "st=$?"
# The dialectsh synopsis omits loadable builtins.
enable -Q 2>&1 | sed 's@\[-dnps\] \[-f filename\]@[-nps]@' >&2; echo "st=${PIPESTATUS[0]}"
compgen -A disabled; enable -n kill; compgen -A disabled; compgen -A enabled ki; enable kill
f(){ :; }; alias f=g; type -a f echo true | sed "s|/usr/bin|B|;s|/bin/|B/|"; type -at echo; type -ap true | sed "s|/usr/bin|B|;s|/bin/|B/|"; type -a nosuch; echo "st=$?"; type -af f
umask 027; umask; umask -p; umask -S; umask -pS; umask -p 022; umask -p
history; echo "st=$?"; history -c; echo "st=$?"; fc -l; echo "st=$?"; fc -s; echo "st=$?"
bind '"\C-x": abort'; echo "st=$?"; suspend; echo "st=$?"; logout; echo "st=$?"
cd / && rm -rf "$d"
