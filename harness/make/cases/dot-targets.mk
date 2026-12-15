#! printf '$(info files=$(MAKEFILE_LIST))\n' > extra.mk
#> -rR
#> -rR -f Makefile -f ./extra.mk out
#> -rR out
#> -rR ././out
#> -rR all
#> -rR variable pattern.x static.x second
include ./generated.mk
././out:;@echo $@
.PHONY: ./all ./out ./variable ./pattern.x ./static.x ./second
all: ./out .//out | ./order
	@echo '$@|$^|$+|$|'
./order:;@echo $@
./variable: V = local
variable:;@echo '$@|$(V)|$(MAKECMDGOALS)'
./%.x: ./%.in
	@echo '$@|$<|$*'
./static.x: ./%.x: ./%.in
	@echo '$@|$<|$*'
pattern.in static.in:;
.SECONDEXPANSION:
second: $$(addprefix ./,out order)
	@echo '$@|$^'

./generated.mk:
	@echo '$@'; printf 'LOADED := yes\n' > $@
