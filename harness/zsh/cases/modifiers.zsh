p=/a/b/c.tar.gz
print -r -- ${p:h} ${p:t} ${p:r} ${p:e} ${p:t:r}
print -r -- $p:h $p:t
print -r -- ${p:h:h} ${p:h2}
f=file
print -r -- ${f:h} ${f:e}
print -r -- ${p:s/b/B/} ${${:-aaa}:gs/a/b/}
print -r -- ${${:-MiXed}:l} ${${:-MiXed}:u}
print -r -- "$p:t"
host=example port=80
print -r -- "$host:$port"
print -l JAMES${(u)${=:-$(echo yes yes)}}JOYCE
baz=foo/bar; zab=oof+rab
print ${baz:s/\//+/}
print "${baz:s/\//+/}"
print ${zab:s/+/\//}
file=/one/two/three/four; print ${file:h:h} ${file:t:r}
tmp="a\\b/c"; print -r -- ${tmp:gs/\\/\\\\/} ${tmp:s/\//+/}
x=one/two; print ${x:s/\//X&Y/} ${x:s/\//X\&Y/} ${x:s/o/%/} "${x:gs/o/[&]/}"
