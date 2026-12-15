# Nested bash: every `bash ...` in a script is the same shell, hashed or not (the first one only was in-process,
# later ones ran whatever bash the hash table named); `bash` as the last command of a job or of the -c string is that
# process, so a signal sent to it runs the nested shell's EXIT trap

"$BASH" -c 'for i in 1 2 3 4; do bash -c '"'"'echo "$BASH_VERSION"'"'"'; done | sort -u | wc -l
bash -c :; v1=$(bash -c '"'"'echo "$BASH_VERSION"'"'"'); hash -t bash >/dev/null && echo hashed; v2=$(bash -c '"'"'echo "$BASH_VERSION"'"'"'); [ "$v1" = "$v2" ] && echo same
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in 1 2 3; do env bash -c '"'"'echo "$BASH_VERSION"'"'"'; command bash -c '"'"'echo "$BASH_VERSION"'"'"'; done | sort -u | wc -l
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'bash -c '"'"'trap "echo exittrap" EXIT; /usr/bin/sleep 3; echo after'"'"' & sleep 0.5; kill $!; wait $!; echo "st=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'bash -c '"'"'trap "echo exittrap" EXIT; trap "echo term; exit 3" TERM; /usr/bin/sleep 3; echo after'"'"' & sleep 0.5; kill $!; wait $!; echo "st=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(bash -c '"'"'trap "echo exittrap" EXIT; /usr/bin/sleep 3; echo after'"'"') & sleep 0.5; kill $!; wait $!; echo "st=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
