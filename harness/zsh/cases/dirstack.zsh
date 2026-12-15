# AUTO_PUSHD, PUSHD_IGNORE_DUPS, PUSHD_MINUS; pushd and popd quiet outside an interactive shell
mkdir -p d1 d2
top=$PWD
show() { print -r -- ${$(dirs)//$top/P} }
pushd d1; pushd ../d2; show
setopt autopushd pushdignoredups
cd ..; show; cd d1; show; cd ..; show; cd d2; cd ../d1; show
dirs -v | wc -l
popd; print ${PWD//$top/P}; popd; print ${PWD//$top/P}
cd $top; dirs -c
pushd d1; pushd ../d2; pushd ..; setopt pushdminus
popd +0; show; popd -0; show
