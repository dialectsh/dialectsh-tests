# sort: g in a key (probe 2, task 259: -k3,3gr was refused), a key's end is its field's end and not the separator
# after it (task 298: cache.ttl= sorted before cache=), leading blanks kept without b, r for one key, numbers with
# decimals and signs, a stable -s, and the locale's collation from the built-in sort itself in every mode (bash mode
# used to hand sort to the host's under a UTF-8 LANG, so -k3,3gr worked or not by environment)
printf 'a,x,3.5\nb,y,1e1\nc,z,-2\nd,w,abc\ne,v,inf\nf,u,-3.25\ng,t,-3.5\nh,s,0x10\ni,r,\n' > s.csv
printf 'cache=1\ncache.ttl=300\ncache.size=5\nca=2\nCache=3\ncache_x=4\na==b\n' > kv
printf 'x  b 2\nx a 10\nx\tc 1\ny  a 3\nx b 2\n' > ws
printf '10\n9\n-3.5\n-3.25\n1.5\n1.25\n 7\n+4\n1,000\nabc\n\n-0\n0\n' > nums
printf 'b 1\na 2\nb 0\na 1\nB 3\nc 1\n' > st
printf 'Apple\napple\nbanana\nBanana\n_x\n.y\nZ\nz\n' > loc
for l in C en_US.UTF-8; do
  export LC_ALL=$l
  echo "== $l"
  for c in '-t, -k3,3gr s.csv' '-t, -k3gr s.csv' '-t, -k3,3g s.csv' '-t, -k3,3n s.csv' '-t, -k3,3nr s.csv' '-g nums' \
    '-n nums' '-rn nums' '-u -n nums' '-t= -k1,1 kv' '-t= -k1 kv' '-t= -k2,2 kv' '-t= -k1,1r kv' '-t= -k1.2,1.3 kv' \
    '-t= -k1,1.3 kv' 'kv' '-f kv' '-k2 ws' '-k2,2 ws' '-b -k2,2 ws' '-k2b,2 ws' '-k3n ws' '-s -k1,1 st' \
    '-s -f -k1,1 st' '-k1,1 st' '-u -k1,1 st' '-k2,2 -k1,1r ws' '-k1,1 -k2,2n st' '-nr -k2,2 st' '-r -k2,2n st' \
    'loc' '-f loc' '-r loc' '-u loc' '-d loc' '-i loc' '-M loc' '-V loc' '-k1.2 kv' '-k1.2b kv' '-t= -k2n kv' \
    '-t, -k3,3g -k1,1r s.csv'; do
    # (BASHDIFF_SKIP noi18n: a host sort without the multibyte patch folds no case in UTF-8; -f not compared there)
    case "$l $c $BASHDIFF_SKIP" in *UTF-8*-f*noi18n*) continue;; esac
    printf -- '-- sort %s\n' "$c"; sort $c
  done
  sort -t' ' -k2,2 -u st; sort -k2,2 -t' ' -s st
  printf 'b\0a\0c\0' | sort -z | tr '\0' '|'; echo
  printf "a ,1\na,2\n" | sort -t, -k1,1b; printf "a ,1\na,2\n" | sort -b -t, -k1,1
  sort -c nums 2>/dev/null; echo "c: $?"; sort -C kv; echo "C: $?"; sort -n -c nums 2>/dev/null; echo "nc: $?"
done
