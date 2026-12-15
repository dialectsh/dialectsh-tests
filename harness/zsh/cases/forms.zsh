# zsh's short and extra forms, as plugins write them
for x (p q
r) print -r -- x=$x
for d ( 1 2 ); do print d=$d; done
for x in a b; print -r -- short=$x
for k v in a 1 b 2 c; do print -r -- "$k|$v"; done
function a1 \
  a2 {
  print -r -- fn $0
}
a1; a2
e() {}
e; print e=$?
if true; then
  # only a comment
else
  print no
fi
{ print bg } &|; sleep 0.5
u=a+b+c
print -r -- ${u:gs/+/ /} ${u:s/+/-/}
for os in darwin13 freebsd linux-gnu; do
  case $os in
    (darwin|freebsd)*) print -r -- bsd $os ;;
    (linux*) print linux ;;
  esac
done
print -r -- a >| o.txt; print b >>| o.txt; print c >>! o.txt; cat o.txt
x=42; [[ $x == <-> ]] && print num
case 3a in <->) print bad;; <->*) print ok;; esac
