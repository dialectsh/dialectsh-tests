mkdir -p src/nested
touch src/main.c src/nested/input.c
shopt -s globstar nullglob
GLOBIGNORE=src
files=(**/*.c)
echo "${#files[@]}" "${files[@]}"
echo **
GLOBIGNORE=src/main.c
echo **/*.c
GLOBIGNORE='src/*'
echo **/*.c
