export E := `echo exported-bt >&2; echo e`
_pe := env_var("JUST_TEST_DEFINITELY_UNSET")
plain := "p"
_priv := "q"
r:
    echo {{plain}}
