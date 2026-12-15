# unset -m, unset -f -m, set -A, set +A, for over positional parameters with several names
fzf_setup_a() { :; }; fzf_setup_b() { :; }; other() { :; }
unset -f -m "fzf_setup_*"; print ${(ok)functions}
zz1=1 zz2=2 zy=3; unset -m "zz*"; print ${+zz1} ${+zz2} $zy
set -A arr a b c; print $arr $#arr; set +A arr x; print $arr
set -- p q; print $@; set -e; print ok
f() { for 1 2 3; do print -r -- "$1|$2|$3"; done; print -r -- "$1"; }; f a b c d e
set -- x y z w; for a b; do print $a-$b; done
aliases[x=y]="lorem ipsum"; aliases[ll]="ls -l"; alias ll; print $aliases[ll]
a=(1 2 3 4 5); shift 2 a; print $a; shift a; print $a; set -- p q r; shift; print $@; shift 2; print $#; f() { shift 9; print st=$? }; f
