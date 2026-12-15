# numeric ranges, the n qualifier and NUMERIC_GLOB_SORT, NO_CASE_GLOB, (#i), quoted ~
mkdir n && cd n && touch c1.part c2.part c10.part c11.part c9.part A.TXT b.txt Pic.TIF
print -r -- c*.part(n)
print -r -- c*.part(nOn)
setopt numeric_glob_sort
print -r -- c*.part
unsetopt numeric_glob_sort
print -r -- c<1-9>.part(n)
print -r -- c<10->.part(n)
print -r -- c<-2>.part(n)
setopt nocaseglob
print -r -- *.txt *.tif
unsetopt nocaseglob
print -r -- *.tif(N)
for x in 5 0 12 3 abc 007 20 21; do
  r=
  [[ $x == <1-> ]] && r+=a
  [[ $x == <5-20> ]] && r+=b
  [[ $x == <-2> ]] && r+=c
  [[ $x == <-> ]] && r+=d
  [[ $x == <1-10> ]] && r+=e
  print -r -- "$x:$r"
done
setopt extended_glob
for f in (#i)*.tif; do print -r -- $f; done
a=( (#i)*.TXT (#i)p* ); print -r -- $a
case ABC in (#i)abc) print ci-case;; esac
[[ ABC == (#i)a(#I)BC ]] && print ci-on-off
[[ ABc == (#i)a(#I)BC ]] || print ci-off
for f in 'x~' 'ab' 'x~y' 'a#'; do
  case $f in
    *'~') print -r -- "lit $f";;
    *'~'*) print -r -- "mid $f";;
    a'#') print -r -- "hash $f";;
    *) print -r -- "other $f";;
  esac
done
v='~'; [[ 'x~' == x$v ]] && print tilde-var
{ y=2; z=3 }; print $y $z
[[ -n x ]] && { y=4; z=5 }
print $y $z
