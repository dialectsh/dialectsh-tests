# a recipe that expands to nothing runs nothing: GNU still says "'t' is up to date" (t/gen seed make 128)
#> t0
#> t1
#> t2
#> t3
#> t4
#> t5
#> t0 t1 t4
#> -n t0 t4
#> -j2 t0 t1 t4
#> -j2 t3 t5
E =
t0:
	$(info in $@)
t1:
	$(E)
	$E
t2: t0
t3: t0
	@:
t4: t0 t1
	$E
.PHONY: t5
t5:
	$E
