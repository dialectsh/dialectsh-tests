# sort -V orders as coreutils: digit runs as numbers, suffixes like .tar.gz cut first, '~' before the end; lines
# equal as versions (1.0, 1.00, 01.0) are one line under -u, also through a key; equal lines are kept without -u
printf '%s\n' 1.0 1.00 01.0 2.1 2.1 1.10 1.9 1.0-rc1 1.0~rc1 1.0a 1.0.1 abc-123 abc-123-rc1 a A \
  foo-1.2.tar.gz foo-1.10.tar.gz foo.tar.gz x10y x9y x09y '' -1 .5 > v
export LC_ALL=C
for f in -V -Vu -Vr -Vru "-V -k2 -u"; do echo "$f:" $(sort $f v); done
printf 'b 1.0\na 1.00\nc 2\n' | sort -Vu -k2
rm v
