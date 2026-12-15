# a colon that comes from a variable in the prerequisites makes a static pattern rule (t/gen seed make 151)
#> one
#> -k two
#> three
#> -n four
#> five
C = :
P = t%$C %.c
ifeq ($(MAKECMDGOALS),one)
one: a$Cb
endif
ifeq ($(MAKECMDGOALS),two)
two: a b$C c
endif
ifeq ($(MAKECMDGOALS),three)
three t1: $P
	@echo $@ from $<
endif
four five: f%: $(addsuffix .c,%)
	@echo $@ from $<
five.c four.c:
	@echo $@
