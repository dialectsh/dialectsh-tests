#> -rR a.o
#> -rR a.q
# a match-anything rule is not used when a more specific pattern matched, even one that cannot be made
%:;@echo ANY $@
%.o: missing;@echo GOOD
