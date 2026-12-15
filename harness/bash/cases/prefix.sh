BATS_A=1; BATS_B=2; export BATS_C=3; KEEP=(BATS_B BATS_Q)
show() { echo "names: ${!BATS_@}"; echo "Q=${BATS_Q-unset}"; env | command grep '^BATS_' | sort; }
unsetter() {
  for v in "${!BATS_@}"; do
    for k in "${KEEP[@]-}"; do
      if [[ $v == "$k" ]]; then continue 2; fi
    done
    unset "$v"
  done
  "$@"
}
BATS_Q=qq unsetter show
echo "after Q=${BATS_Q-unset} A=${BATS_A-unset} C=${BATS_C-unset}"
f() { echo "in f: $X"; bash -c 'echo "child X=${X-unset}"'; }
X=tmp f; echo "X after: ${X-unset}"
for i in 1 2 3; do for j in a b; do [[ $j == b ]] && continue 2; echo "$i$j"; done; done
for i in 1 2 3; do for j in a b; do [[ $i == 2 ]] && break 2; echo "$i$j"; done; done
