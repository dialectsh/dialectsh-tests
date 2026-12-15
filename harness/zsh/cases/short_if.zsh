# zsh short forms: if cond { } elif cond { } else { }, if cond command, while cond { }
x=1
if (( x )) { print a } else { print b }
if [[ $x = 2 ]] {
  print c
} elif true; then print d; fi
if [[ $x = 3 ]] { print e }
while (( x < 3 )) { (( x++ )); print w$x }
if [[ -n $x ]] print short
if (( x > 5 )) { print g } elif (( x > 1 )) { print h }
echo end
case ab in
 a*) print 1 ;|
 *b) print 2 ;;
 *) print 3 ;;
esac
x=; print ${x:-%F{green}} ${x:-a{b}c} "${x:-a{b}c}"
if {  [[ a != */* ]] || false } && ! (true) >/dev/null 2>&1; then print elif-brace; fi
while { (( i++ < 2 )) } { print w$i }
