export E := `echo exported-bt >&2; echo e`
a := `echo a-bt >&2; echo a`
b := a + "b"
_c := `echo private-bt >&2; echo c`
r:
    echo {{b}}
