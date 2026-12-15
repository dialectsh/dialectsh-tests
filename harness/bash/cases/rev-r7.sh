cd "$(mktemp -d)"; touch .hid a B _c C1 c2 x.o y.c
echo .*; echo *; for f in .*; do echo "f=$f"; done
GLOBIGNORE='*.o:.hid'; echo *; unset GLOBIGNORE
shopt -s dotglob; echo *; shopt -u dotglob
LC_ALL=C; echo *
