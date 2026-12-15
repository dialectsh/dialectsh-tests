mkdir -p api/build tools mirror
: >tools/build
ln -s ../api/build mirror/build
printf '<%s>\n' */build/ */b*/ t*/build/
compgen -G '*/build/' | sort
shopt -s nullglob
printf '<%s>\n' t*/build/ end
shopt -s dotglob
printf '<%s>\n' */build/
