# which group matched what, as GNU sed and grep and bash's =~ (glibc) decide it: inside the leftmost-longest match
# the pattern is read from the left, each choice taking its first option after which the rest still matches. An
# optional or repeated alternation does not take its longest branch ((http|https)?), an empty first branch is tried
# after the second ((|\+49)), and x{1,n}'s first copy takes the most. . matches NUL in sed and grep
for p in '(a|ab)?(.*)' '(a|ab)(.*)' '(ab|a)?(.*)' '(a|ab)*(.*)' '(ab|a)*(.*)' '(a|ab)+(.*)' '(http|https)?(.*)' \
  '(|\+49)(.*)' '(\+49|)(.*)' '(a|ab|abc)?(c*)' '((a)|(ab))?(.*)' '(a*|ab)(.*)' '(a|)*(.*)' '(|a)+(.*)' \
  '(a*a){1,2}(.*)' '(a*a){0,2}(.*)' '(.+){1,3}(.*)'; do
  for s in ab abab https://e +49123 abc aab aaaa; do
    printf '%s %s: %s ' "$p" "$s" "$(printf '%s\n' "$s" | sed -E "s/^$p\$/[\1][\2]/")"
    [[ $s =~ ^$p$ ]] && printf '[%s][%s]' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"; echo
  done
done
echo https://e | sed -E 's/^(http|https)?(.*)$/[\1][\2]/'
echo +49123 | sed -E 's/^(|\+49)(.*)$/[\1][\2]/'
printf 'x=1,y=22,z\n' | sed -E 's/^(([a-z])=([0-9]+),)*(.*)$/\2 \3 \4/'
printf 'aab\n' | grep -oE '(a|ab)*'
printf 'ab\0cd\n' | sed 's/./x/g' | od -An -tx1
printf 'a\0b\n' | grep -ao . | od -An -tx1
printf 'a\0b\n' | sed -E 's/a.b/X/' | od -An -tx1
# a starred alternation's last pass: a nullable first branch that only a * makes empty does not win over a later
# branch that reads more ((a*|b)* on ab), while an a? or a{0,2} branch does not take the pass's start from a longer one
for p in '(a*|b)*(.*)' '(a{0,2}|b|ba)*(.*)' '(a?|b|ba)*(.*)' '(a*|b|ba)*(.*)' '(a?|ba|b)*(.*)' '(b|a?|ba)*(.*)' \
  '(a*|b|bc)*(.*)' '(a?|b)*(.*)' '(|b|ba)*(.*)' '(c*|b|ba)*(.*)'; do
  for s in ab ba abc bba aba; do
    printf '%s %s: %s\n' "$p" "$s" "$(printf '%s\n' "$s" | sed -E "s/^$p\$/[\1][\2]/")"
  done
done
echo ab | sed -E 's/^(a*|b)*(.*)$/[\1][\2]/'
echo ba | sed -E 's/^(a{0,2}|b|ba)*$/[\1]/'
