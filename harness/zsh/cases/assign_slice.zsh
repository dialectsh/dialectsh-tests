# zsh assignment: slices, list into an element, a scalar's characters, += on arrays, path tied to PATH
a=(1 2 3 4 5); a[2]=(42 43); print -r -- $a
a=(1 2 3 4 5); a[1,4]=(42 43); print -r -- $a
a=(1 2 3 4 5); a[7,8]=(42 43); print -r -- "${(q@)a}"
a=(1 2 3 4 5); a[-3,-2]=(x y z); print -r -- $a
a=(1 2 3 4 5); a[-7]=42; print -r -- $a
a=(1 2 3); a[2]+=(a b); print -r -- $a
s=abc; s[2]=x; print -r -- $s
s=abc; s[-1]=x; print -r -- $s
s=abc; s[-5]=x; print -r -- $s
s=abc; s[2,40]=x; print -r -- $s
s=sting; s[2]+=art; print -r -- $s
a=(first second); a+=last; print -rl -- $a
PATH=/a:/b:/a
path=(/x $path); print -r -- $PATH
path+=/zz; print -r -- $PATH $path[-1]
path+=(/q); print -r -- $PATH
typeset -U path; print -r -- $PATH
path=(/a /a /b); print -r -- $PATH
PATH=/usr/bin:/bin
print -r -- ${(q)x}x "${(q):-}"
