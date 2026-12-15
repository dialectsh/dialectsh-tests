#! mkdir src; touch src/a.c src/b.c x.in
#>
#> -n
OBJ = obj/a.o obj/b.o
all: $(OBJ) x.out
obj/%.o: src/%.c | obj
	@echo compile $< to $@ stem $*
obj:
	@echo mkdir obj
%.out: %.mid
	@echo $@ from $<
%.mid: %.in
	@echo $@ from $< ; touch $@
