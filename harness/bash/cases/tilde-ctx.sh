# tilde: a prefix ends at : in every word; none after /# or /%; ${x=word} and pattern/replacement words are no assignment context; ~N, ~+N, ~-N from the directory stack
HOME=/h
h=$HOME/foo; lit='~/foo'; end='foo~'
echo ${h/#~/T} ${h/%~/T} ${lit/#~/T} ${end/%~/T}
echo ${lit/#~\//T} ${h/#~*/T} ${lit/#~*/T}
echo "${h/#~/T} ${lit/#~/T}"
x=${h/#~/T}; echo "$x"
arr=("$h" "$lit" "$end"); echo ${arr[@]/#~/T} ${arr[@]/%~/T} ${arr[@]/~/T}
cd /; plus='~+/foo'; echo ${plus/#~+/T} ${plus/#~/T} ${PWD/#~+/T} ${PWD/~+/T}
[[ ${lit/#~/T} == T/foo ]] && echo "in a conditional"
case ${h/#~/T} in "$h") echo "in a case word" ;; esac
y='a  b'
v=${u:-x:~}; echo "[$v]"; v=${y/b/x:~}; echo "[$v]"; v=${y/a/~:~}; echo "[$v]"; v=${y#a:~}; echo "[$v]"; v=${y/a/${u:-x:~}}; echo "[$v]"
unset u; v=${u:=x:~}; echo "[$v] [$u]"; unset u; declare w=${u:=x:~}; echo "[$w] [$u]"
var='a  b'; echo "[${var/a/~;~}] [${var/a/~,~}] [${var/a/~ ~}] [${var/a/~x}]"; echo [${var/a/~;~}]; echo "[${var/a/~:~}] [${var/a/~/;}]"
echo ~:~/bin; var=~:~/bin; echo "$var"; PATH=/usr/bin:~:/bin:~/local; echo "$PATH"; PATH=/usr/bin:/bin
unset u; v=${u=~/a:~}; echo "[$v]"; v=${y/#a/~}; echo "[$v]"; v=${y#${q:-~}}; echo "[$v]"; v=${q:-${q:-x:~}}; echo "[$v]"; v="${q:-x:~}"; echo "[$v]"
h=/h/foo; echo ${h#~} ${h##~} "[${h%~/foo}]"; echo ~:x ~:~ a:~; echo ${q:-~:x}; x=~:~; echo $x
cd /tmp; pushd /usr >/dev/null; pushd /etc >/dev/null; echo ~0 ~1 ~2 ~3 ~+0 ~+1 ~-0 ~-1 ~-2 ~-3 ~+ ~01 ~/x ~1/x ~1:y; x=~1; echo "$x"
