# find -printf directives as findutils (blind run 323: %y was "bad -printf %y", and with 2>/dev/null the listing
# simply vanished); a bad directive is refused before any output
export TZ=UTC
mkdir -p src/sub backup
echo hello > src/a.txt; echo e > 'src/sub/e*.txt'; ln -s a.txt src/link; ln -s nowhere src/dang; mkfifo src/fifo
touch -h -d '2026-01-02T03:04:05.123456789Z' src/a.txt src/link 'src/sub/e*.txt'
find src backup -mindepth 0 -printf '%y %Y %p|%P|%f|%h|%H|%d|%m|%M|%l\n' | sort -k3
find src -type f -printf '%s %k %n %-8f|%8p|%TY-%Tm-%Td %TH:%TM|%T@|%T+|%TT|%t\n' | sort
find . -maxdepth 0 -printf '[%h] [%f] [%P] [%H]\n'
find src/ -maxdepth 0 -printf '[%h] [%f] [%P] [%H]\n'
find /tmp //tmp / -maxdepth 0 -printf "[%h] [%f]\n"
find src -name a.txt -printf 'x\101\ty\\z %% %5s|%-5s|%05d|\c not this' | od -c
echo
find src -name a.txt -printf '%u %g\n' | { read -r u g; [ "$u" = "$(id -un)" ] && [ "$g" = "$(id -gn)" ] && echo owner ok; }
find src -printf 'trail %' > out 2>&1; echo "trailing %: $? $(wc -c < out)"
echo after
# %t %a %c alone, after a numeric directive, and with a width (the date length overwrote the format's)
find src/a.txt -printf '%t|\n'; find src/a.txt -printf '%5s %t|\n'; find src/a.txt -printf '%40t|%-40c|\n' | sed 's/[A-Z][a-z][a-z] [A-Z][a-z][a-z] [ 0-9][0-9] [0-9:.]* [0-9]*/DATE/g'
find src/a.txt -printf '%a|\n' | wc -c; find src/a.txt -printf '%c|\n' | wc -c
# -regex in a loop (its compiled pattern is freed after each run)
for i in 1 2 3; do find src -regextype posix-extended -regex '.*/[a-z]+(foo|bar)*\.txt'; done
