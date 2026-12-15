# a here-document body that does not parse fails its command when expanded (status 1), the script goes on
T=$(mktemp -d); export T; cd "$T"
cat > hdb.sh <<'XX'
cat <<EOF
a $(echo hi b
EOF
echo "rc=$?"
cat <<EOF >"$T/out"
a ${USER b
EOF
echo "rc=$?"; ls "$T"
f() { cat <<EOF
${x
EOF
echo in; }; f; echo "rc=$?"
cat <<EOF
a $((1 + b
EOF
echo "rc=$?"
x=$(cat <<EOF
${
EOF
); echo "rc=$? [$x]"
cat <<X
a $(if) b
X
echo "rc=$?"
set -e; cat <<EOF
${q
EOF
echo not reached
XX
"$BASH" hdb.sh 2>/dev/null; echo "exit=$?"
cd /; rm -r "$T"
