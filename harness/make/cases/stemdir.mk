#! mkdir -p build; touch build/foo.c foo.c
#> -r build/foo.o
#> -r foo.o
# the shortest stem wins, a slashless pattern's stem counted with its directory: build/%.o (foo) before %.o (build/foo)
%.o: %.c
	@echo generic $*
build/%.o: build/%.c
	@echo specific $*
