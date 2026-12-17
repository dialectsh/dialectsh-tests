# xargs: a command killed by a signal makes xargs say so and end with 125 (in a pipeline xargs is a process of its own)
printf "a\n" | xargs sh -c 'kill -TERM $$'; echo "rc=$?"
# (BASHDIFF_SKIP oldfind: findutils before 4.10 tells only the first of the two; its messages not compared there)
case " $BASHDIFF_SKIP " in *" oldfind "*) printf "a\nb\n" | xargs -n1 -P2 sh -c 'kill -TERM $$' 2>/dev/null;; *) printf "a\nb\n" | xargs -n1 -P2 sh -c 'kill -TERM $$';; esac; echo "rc=$?"
xargs sh -c 'kill -TERM $$' < /dev/null; echo "rc=$?"
echo a | xargs sh -c 'exit 3'; echo "rc=$?"
echo a | xargs sh -c 'exit 255'; echo "rc=$?"
echo a | xargs sh -c 'kill -TERM $$' | cat; echo "${PIPESTATUS[1]}"
