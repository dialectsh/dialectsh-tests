# :h and :t with counts, repeated and trailing slashes
p=/one/two/three/four
print ${p:h} ${p:h2} ${p:h3} ${p:t2} ${p:t3} ${p:h:h}
q=one/two//three/
print ${q:h} ${q:t} ${q:t2}
r=a; print ${r:h} ${r:t}; s=/; print ${s:h} ${s:t}
a=(/x/y/z /p/q); print ${a:h} ${a:t2}
u=/a/b/; print ${u:t2} ${u:h2}; v=x//; print ${v:h} ${v:t}
