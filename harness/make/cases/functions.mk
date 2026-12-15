#>
L = c b a b
P = src/x.c src/y.c lib/z.h
all:
	@echo 1 $(sort $(L)) / $(words $(L)) / $(word 2,$(L)) / $(wordlist 2,3,$(L)) / $(firstword $(L)) $(lastword $(L))
	@echo 2 $(dir $(P)) / $(notdir $(P)) / $(suffix $(P)) / $(basename $(P))
	@echo 3 $(addprefix -I,a b) $(addsuffix .o,a b) $(join a b c,1 2)
	@echo 4 $(filter %.c,$(P)) / $(filter-out %.c,$(P)) / $(findstring b,abc) [$(findstring x,abc)]
	@echo 5 $(subst a,A,banana) $(patsubst %.c,%.o,$(P)) $(P:.c=.o) $(P:src/%.c=obj/%.o)
	@echo 6 [$(strip   a   b  )] $(if $(L),yes,no) $(if ,yes,no) [$(if ,yes)] $(or ,,x,y) [$(and a,,b)] $(and a,b)
	@echo 7 $(foreach w,$(L),[$(w)]) $(origin L) $(origin CC) $(origin HOME) $(origin nope) $(origin @) $(flavor L) $(flavor nope)
	@echo 8 $(value P) $(shell echo hi; echo there) $(call rev,1,2)
	@echo 9 $(abspath /a/b/../c/./d) $(intcmp 1,2,lt,eq,gt) $(let a b,1 2 3,$(b)-$(a))
	@echo 10 $(patsubst %,x%y,a b) $(filter a% %c,ab cc dd) $(sort )
	@echo 11 $(subst  ,-,a b c) $(notdir a/) [$(dir a)]
rev = $(2) $(1)
