#> -rR a.o
#> -rR ab.o
#> -rR a.x
#> -rR a.y
#> -rR a.z
# implicit rules: no empty stem; a pattern rule with the same targets and prerequisites replaces the old one, and
# without a recipe cancels it; an order-only prerequisite that cannot be made rules a candidate out
a%.o:;@echo stem $*
%.x:;@echo OLD
%.x:;@echo NEW
%.y:;@echo BAD
%.y:
%.z: | missing;@echo BAD
%.z:;@echo GOOD
