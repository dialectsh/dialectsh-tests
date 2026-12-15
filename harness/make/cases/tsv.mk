#>
#> sub
#> CFLAGS=cmd
CFLAGS = -O2
all: sub other f.x
sub: CFLAGS += -g
sub: dep
	@echo sub $(CFLAGS)
dep:
	@echo dep $(CFLAGS)
other:
	@echo other $(CFLAGS)
%.x: V = pattern
f.x:
	@echo f.x $(V)
