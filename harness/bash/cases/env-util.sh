# env, nohup, nice, timeout, xargs and time run utilities only: never a builtin or function of the shell
# (env set -e must not change the shell); a builtin that is also a utility runs the utility
export LANG=C
f() { echo fn; }
env -i set -e; echo "[${-//[hB]/}]"; false; echo survived
env cd /; pwd
env x=1 export y=2; echo "[$y]"
env f; echo "st=$?"
env alias a=b; alias
nohup set -e 2>&1; echo "[${-//[hB]/}]"
nice cd /; pwd
# (BASHDIFF_SKIP oldfind: findutils before 4.11 words xargs's "cannot run" message differently; not compared there)
case " $BASHDIFF_SKIP " in *" oldfind "*) exec 3>&2 2>/dev/null;; *) exec 3>&2;; esac
echo / | xargs cd; pwd
timeout 1 export z=1; echo "[$z]"
xargs f </dev/null
exec 2>&3 3>&-
env echo hi; env true; echo $?
env printf '%s\n' p; env test 1 = 1; echo $?
echo a | xargs echo x; timeout 5 echo t; nice echo n; nohup echo h 2>&1
