#! touch -d 2000-01-01 in; touch -d 2001-01-01 out
#> -rR
#> -rR -j2
# a prerequisite remade but left no newer than the target does not make the target out of date
out: in;@echo rebuild
in: FORCE;@touch -r out in
.PHONY: FORCE
