# (ps:$var:) takes the variable's value; (s:$var:) does not; $'\0' keeps its NUL for (0)
line='a;b;;c'; delim=';'
f=("${(@ps:$delim:)line}"); print -r -- ${#f} "${(j:|:)f}"
f=("${(@ps:${delim}:)line}"); print -r -- ${#f}
f=("${(@s:$delim:)line}"); print -r -- ${#f} "${(j:|:)f}"
sep='-'; f=(x y z); print -r -- ${(pj:$sep:)f} ${(j:$sep:)f}
x=$'a\0b\0c'; print -r -- ${#x}
a=(${(0)x}); print -r -- ${#a} "${(j:,:)a}"
typeset -A bym; bym[m]+="a.log"$'\0'; bym[m]+="b.log"$'\0'
a=(${(0)bym[m]}); print -r -- ${#a} $a
# =~ sets MBEGIN, MEND, mbegin and mend (a loop that consumes the matches ends)
s='a{x}b{yy}c'; n=0
while [[ $s =~ '\{([a-z]+)\}' ]]; do
  print -r -- "M=$MATCH b=$MBEGIN e=$MEND m1=$match[1] mb=$mbegin[1] me=$mend[1]"
  s=${s[MEND+1,-1]}
  (( ++n > 5 )) && break
done
t='name={{user}} id={{id}}.'; out=
while [[ $t =~ '\{\{([a-z]+)\}\}' ]]; do out+=${t[1,MBEGIN-1]}"<$match[1]>"; t=${t[MEND+1,-1]}; done
print -r -- "$out$t"
[[ 'héllo wörld' =~ 'w(ö)r(x)?' ]] && print -r -- $MBEGIN $MEND $mbegin[1] $mend[1] "[$match[2]]" $mbegin[2] $mend[2]
[[ abc =~ 'x*' ]] && print -r -- $MBEGIN $MEND
