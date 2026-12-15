# -k: "Target 'G' not remade because of errors" is said for a goal whose prerequisites failed, not for one whose own
# recipe failed or that has no rule
#> -k one
#> -k one two
#> -k -j2 one
#> -k -j2 two one
#> -k nonexist two
#> -k -j2 nonexist
one: ; @exit 3
two: one ; @echo two
