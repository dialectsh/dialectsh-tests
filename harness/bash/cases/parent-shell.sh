# rbenv/pyenv init: which shell started me, from ps -p "$PPID" -o args= or /proc/$PPID/cmdline
cat >probe <<'EOF'
#!/usr/bin/env bash
a=$(ps -p "$PPID" -o 'args=' 2>/dev/null || true); a=${a%% *}
echo "ps: ${a##*/}"
c=$(tr '\0' ' ' </proc/"$PPID"/cmdline); echo "cmdline: $c"
EOF
chmod +x probe
cat >caller.sh <<'EOF'
#!/bin/sh
x="$(./probe)"; echo "$x"
./probe
EOF
chmod +x caller.sh
# (BASHDIFF_SKIP privbash: env finds a bash outside /usr/bin and /bin, which we run as itself, a process whose parent
# is ours; not compared there)
case " $BASHDIFF_SKIP " in *" privbash "*) ;; *) ./caller.sh;; esac
ps -p 1 -o pid= -o comm=
ps -o pid,comm -p 1
ps -p 1 -o comm= >/dev/null; echo "found: $?"
ps -p 4194305 -o pid=; echo "missing: $?"
