# W7-20, W7-35: local path/cdpath make the tied pair local; unset of either unsets both
PATH=/bin:/usr/bin; f(){ local path; echo "[$PATH] ${#path}"; path+=(/q); echo $PATH; }; f; echo $PATH
g(){ local PATH=/z; echo $path; path=(/y); echo $PATH; }; g; echo $PATH $path
h(){ local -a path; path=(/w); echo $PATH; }; h; echo $PATH
k(){ typeset path=(/k /l); echo $PATH; }; k; echo $PATH
m(){ local path=(/x $path); echo $PATH; local cdpath=(/c); echo $CDPATH; }; m; echo $PATH
n(){ local path=/s; echo $PATH; }; n; echo $PATH
CDPATH=/a; unset cdpath; echo ${CDPATH-unset}; CDPATH=/b; unset CDPATH; echo ${cdpath-unset} ${#cdpath}; cdpath=(/c); echo $CDPATH
cdpath+=(/d); echo $CDPATH; unset cdpath; cdpath[2]=x; echo $CDPATH
