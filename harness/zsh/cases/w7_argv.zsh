# W7-23, W7-25: argv and numeric names assign the positional parameters
set -- a; argv=(b c); print $1 $#
argv[1]=X; print $@
argv[2,3]=(p q r); print $@ $#
argv+=(z); print $@
argv=one; print $# $1
set -- a b c; 1=B; print $@; 5=E; print $# "$@"
f() { argv[1]=in; 2=two; print $@; }; f x y; print $@
argv=(); print $#
for 2 in m n; do print $@; done
