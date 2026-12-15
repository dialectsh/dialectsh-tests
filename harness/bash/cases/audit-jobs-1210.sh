# job control and bash findings
# timeout signals what the command started too (GNU timeout's process group): the pipeline ends
timeout .1 /usr/bin/bash -c '/usr/bin/sleep 30 & wait' | cat; echo "timeout ${PIPESTATUS[0]}"
# a job started just before exec still runs (it checked its launcher before the image went)
bash -c 'echo bg-exec & exec /usr/bin/true'; sleep .1
# a job in a stage reading a pipe reads that pipe, not /dev/null
echo piped | { cat & wait; }
echo piped2 | (cat & wait)
f() { cat & wait; }; echo piped3 | f
{ cat & wait; } < /dev/null | cat; echo first-stage-null
# an array local does not start with a temporary assignment's value
la() { local -a a; echo "local -a ${#a[@]}"; }; a=x la
lA() { local -A m; echo "local -A ${#m[@]}"; }; m=z lA
ls1() { local s; echo "local [$s]"; }; s=y ls1
# GLOBIGNORE matches the whole name (its * across slashes)
mkdir -p gi/d/e; touch gi/d/x gi/d/e/f
(cd gi && GLOBIGNORE=d; printf '%s\n' d/*)
(cd gi && GLOBIGNORE='d/*'; printf '%s\n' d/*/* d/* *)
# globstar: ** may stand for no directory before ..; **/** does not go through a link
mkdir -p gs/a gs/d; touch gs/x; ln -s .. gs/d/l
(cd gs && shopt -s globstar; printf '%s\n' a/**/../x; echo --; printf '%s\n' **/**/x; echo --; printf '%s\n' **/x)
# sha256sum -c reads the list from stdin when no file is named, and fails a mismatch
touch app; printf '%064d  app\n' 0 | sha256sum -c 2>/dev/null; echo "sha $?"
sha256sum app | sha256sum -c; echo "sha ok $?"
# install sets the mode asked for (0755 by default) whatever the umask
(umask 077; install -m 755 /dev/null i1; install /dev/null i2; install -d -m 750 id/sub; stat -c '%n %a' i1 i2 id id/sub)
