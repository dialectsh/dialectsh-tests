# cut takes any number of selections (toybox kept 512 in a fixed buffer and overran it from 513)
printf 'a:b:c:d:e\n' > in
for n in 1 512 513 1024 1025 3000; do cut -d: -f"$(seq -s, 1 "$n")" in; echo "st=$?"; done
cut -d: -f"5,$(seq -s, 600 1200),2-3" in
seq 1 2000 | tr '\n' x > long; cut -c"$(seq -s, 1 3 1900)" long | cksum
# an empty --output-delimiter is a NUL with -b and -c too
printf 'abcd\n' | cut -b1,3-4 --output-delimiter='' | od -An -c
printf 'abcd\n' | cut -c1,3 --output-delimiter='' | od -An -c
printf 'abcd\n' | cut -c1,3 --output-delimiter=XY
