# cmp as bats-file's assert_files_equal sees it: -s keeps errors, trouble is status 2, a directory is an error
printf 'a\n' > c1; printf 'a\n' > c2; printf 'b\n' > c3; mkdir d
cmp -s c1 c2; echo "same: $?"
cmp -s c1 c3; echo "differ -s: $?"
cmp c1 c3; echo "differ: $?"
cmp -s c1 d; echo "dir -s: $?"
cmp d c1; echo "dir first: $?"
cmp -s c1 missing; echo "missing -s: $?"
cmp missing; echo "missing alone: $?"
cmp c1 < c2; echo "stdin: $?"
printf 'a\nbb\n' > c4; cmp c1 c4 2>/dev/null; echo "shorter: $?"
