# -k after "No rule to make target": the other prerequisites are still made (t/gen seed make 14)
#> -k
#> -k -j3
#> -k bad
#> -k -j2 bad
#> -k loop
OBJS = missing 2 a.o b.o
t0: $(OBJS)
	@echo t0
%.o: %.c
	@echo compile $< to $@
	@touch $@
a.c b.c:
	@touch $@
# a "Stop." while expanding a recipe ends the run even under -k
X = $(X)
bad: a.o ok later
	@echo bad
ok:
	@echo ok $(X)
later:
	@echo later
loop: a.o
	@echo $(Y)
Y = $(Z)
Z = $(Y)
