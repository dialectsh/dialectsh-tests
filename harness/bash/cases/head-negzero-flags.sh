# -n -0 and -c -0 are "all but the last 0", everything, also when the letter follows others in one word (-qn)
printf 'abc\n' > f
head -qn -0 f | wc -c
head -q -n -0 f | wc -c
head -vn -0 f
head -qc -0 f | wc -c
head -qn-0 f | wc -c
head -qc -00 < f | wc -c
head -qn -1 f | wc -c
printf 'a\nb\n' | head -qvn -0
# -0 with a multiplier GNU knows is zero too (-0K, -0b): everything; the value after --lines/--bytes as its own word
for a in '-c -0K' '-n -0b' '-qn -0b' '-c -00b' '--lines=-0K' '--bytes -0b' '--lines -0' '-n 1 -n -0M' '--lines -0 -n 1'; do
  head $a f | wc -c
done
rm -f f
