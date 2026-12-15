x="it's a \$test"
print -r -- ${(q)x}
print -r -- ${(qq)x}
print -r -- ${(qqq)x}
y="'quoted' \"dq\""
print -r -- ${(Q)y}
print -r -- ${(q-)${:-plain}}
print -r -- ${(q-)${:-has space}}
