#> all
#> -f Makefile all2
#! touch y
#> -f Makefile all3
all: x
	@echo "[$|]"
.INTERMEDIATE: x y
x:;@echo hi > x
all2: z | z
	@echo "[$|] [$^]"
z:;@:
all3: y
y:;@echo made y
