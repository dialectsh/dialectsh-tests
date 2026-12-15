a=(x y)
name=world
cat <<EOF
hello $name $a ${#a}
first $a[1]
EOF
cat <<'EOF'
raw $name
EOF
