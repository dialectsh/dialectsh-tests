# SPDX-License-Identifier: MIT
# Compare each PID field with printf's width: host PIDs can exceed five digits.
# A PID namespace, when available, also exercises the padding itself.
cat > pid-width.sh <<'SH'
sleep 10 & p=$!
jobs -l > jobs.out
IFS= read -r line < jobs.out
printf -v want '[1]+ %5d %-27s%s' "$p" Running 'sleep 10 &'
[[ $line == "$want" ]]; echo "jobs -l: $?"
jobs > jobs.out
IFS= read -r line < jobs.out
printf -v want '[1]+  %-27s%s' Running 'sleep 10 &'
[[ $line == "$want" ]]; echo "jobs: $?"
jobs -p > jobs.out
IFS= read -r line < jobs.out
[[ $line == "$p" ]]; echo "jobs -p: $?"
printf -v padded '%5d' "$p"
{ kill -KILL "$p"; wait "$p"; } 2> bg.err
echo "wait: $?"
IFS= read -r line < bg.err
[[ $line == *": $padded Killed "* ]]; echo "background signal PID: $?"
{ /bin/sh -c 'echo $$ > pid; kill -KILL $$'; } 2> fg.err
echo "foreground: $?"
read -r p < pid
printf -v padded '%5d' "$p"
IFS= read -r line < fg.err
[[ $line == *": $padded Killed "* ]]; echo "foreground signal PID: $?"
{ /bin/true | /bin/sh -c 'kill -KILL $$'; } 2> pipe.err
echo "pipeline: $?"
{ IFS= read -r first; IFS= read -r second; } < pipe.err
line=${first##*: }
read -r p rest <<< "$line"
printf -v padded '%5d' "$p"
[[ $line == "$padded Done "* ]]; echo "pipeline first PID: $?"
line=${second:5}
read -r p rest <<< "$line"
printf -v padded '%5d' "$p"
[[ $line == "$padded Killed "* ]]; echo "pipeline last PID: $?"
SH
"$BASH" pid-width.sh
if command -v unshare >/dev/null && unshare -rpf --mount-proc /usr/bin/true 2>/dev/null; then
  unshare -rpf --mount-proc "$BASH" pid-width.sh
fi
rm -f pid-width.sh jobs.out bg.err fg.err pipe.err pid
