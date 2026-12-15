x=1; ( x=2; cd /; export E=3 ); echo $x $PWD ${E-unset} | sed "s#$PWD#P#"
echo a | read v; echo "v=[$v]"
echo b | while read w; do last=$w; done; echo "last=[$last]"
( exit 7 ); echo $?
f() { exit 5; }; ( f ); echo $?
y=out; z=$(y=in; echo $y); echo $y $z
VAR=pre env | grep '^VAR='; echo "${VAR-unset}"
VAR2=x; env | grep -c '^VAR2='; export VAR2; env | grep '^VAR2='
FOO=1 f2() { :; }; 
g() { echo "G=$G"; }; G=tmp g; echo "G after=${G-unset}"
H=tmp : ; echo "H=${H-unset}"
set -a; AA=1; set +a; env | grep '^AA='
umask 027; ( umask ); umask
export -n VAR2; env | grep -c '^VAR2='
( cd /tmp; pwd ); pwd | sed "s#$PWD#P#"
unset PATH; ls >/dev/null 2>&1 && echo ls-found || echo ls-not-found
