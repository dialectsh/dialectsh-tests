# W7-36, W7-37, W7-38: $dirstack, pushd -q, pwd -r, autoload +X of a built-in library function
mkdir -p a b
top=$PWD
pushd -q a; print $#dirstack ${dirstack//$top/P}
pushd -q ../b; print $#dirstack ${dirstack//$top/P} ${dirstack[1]//$top/P}
popd -q; print $#dirstack ${dirstack//$top/P}
dirstack=($top/a $top/b); print ${dirstack//$top/P}
dirstack+=(/); print ${dirstack//$top/P}
popd -q; print ${PWD//$top/P}
popd; print ${PWD//$top/P}
cd $top; ln -s a la; cd la; pwd | sed "s|$top|P|"; pwd -r | sed "s|$top|P|"; pwd -P | sed "s|$top|P|"
autoload -Uz is-at-least; autoload +X is-at-least; print "+X:$?"; is-at-least 5.1 && print ok
