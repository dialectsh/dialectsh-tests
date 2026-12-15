# function forms: a a b() { } with a redirection, function f () cmd, function f$$ (), anonymous function arguments with glob groups
a a b() {
  read word
  print $0: $word
} <<<redirection
b
a
function foo () print bar
foo
function f$$ () { print dyn }; f$$
touch yes no
() { echo $1 } (y|z)*
(echo here)
() { echo $* } some (y|z)*
() { echo empty };(echo here)
