s=hello
print -r -- $s[1] $s[2,4] $s[-1] ${s[-3,-1]}
print -r -- ${#s}
print -r -- ${(l:8:)s} "${(r:8::.:)s}" ${(l:8::0:)${:-42}}
print -r -- ${s:u}
print -r -- ${(s::)s}
print -r -- ${(j:,:)${(s::)s}}
a=(one two three); print -l "<${a[@]:1:1}>" "<${a[*]:0:2}>" "${a:1}" "${a[2]:1}" ${a:1:1}; s=hello; print "${s:1:2}"
