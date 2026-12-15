# "Recursive variable references itself": GNU names the line that set the variable (t/gen seed make 161)
#> a
#> b
#> c
#> d
#> e 'X=$(X)'
#> f
A = 1
X = $(Y)

Y = $(X)
W = w
W += $(W)
a:
	@echo $(A)
	@echo $(X)
b:
	@echo $(W)
c: c-$(if $(filter c,$(MAKECMDGOALS)),$(W))
d: T = $(T)
d:
	@echo $(T)
e:
	@echo $(X)
f: V = $(U)
f: U = $(V)
f:
	@echo $(V)
