# { and } glued to words: {echo a}, f() {cmd}, an unbalanced } closing; zsh not-found messages
{ echo a{b} }
{ echo a}
{ echo ${x:-y}}
{echo a}
f() {echo b | tr b c}; f
g() {print -r -- x'}'}; g
{ echo d; }
echo {e}
echo {a,b}
{echo,hi}
{echo x}
{}
x={a}; echo $x
