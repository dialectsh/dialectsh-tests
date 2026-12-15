#> -rR abc.o
#> -rR abd.x
#> -rR ab.o
# pattern-specific variables: a shorter stem (a more specific pattern) is in effect last; an empty stem matches none
W = global
ab%.o: V = specific
%.o: V = general
abc.o ab.o:;@echo $(V)
%.x: W += general
ab%.x: W += specific
abd.x:;@echo $(W)
