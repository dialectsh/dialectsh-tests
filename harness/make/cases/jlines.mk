# under -j each recipe line still runs in a shell of its own ($(SHELL) $(.SHELLFLAGS)): cd, variables and exit stay
# in their line, an ignored failure is reported with its status, $0 is the shell's name
#> -j2 a
#> -j2 b
#> -j2 c
#> -j2 d
#> d
#> -j2 d SHELL=/bin/bash
#> -j3
a:
	@cd /; X=1; echo a1 $$X $$PWD
	@echo a2 "[$$X]" $$(test "$$PWD" = / && echo root || echo here)
b:
	@echo b1
	-@echo 'unbalanced ) here'; exit 7
	@echo b2
c:
	@exit 0
	@echo c2
d:
	@echo d1 $(SHELL) $$0
	@echo $(shell echo $$0)
.PHONY: a b c d
