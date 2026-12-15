# W7-41: the :& modifier repeats the last :s, :g& everywhere
s=aaa; print ${s:&}
print ${s:s/a/b/:&}; print ${s:&}; print ${s:g&}
t=xax; print ${t:&}
a=(aa ba); print ${a:s/a/z/:&}
print ${s:gs/a/c/:&} ${s:fs/a/q/}
