#! mkdir -p src ord; touch src/x1.c src/x2.c src/b.c src/a.c src/c.h ord/z ord/a
#> -rR all
#> -rR missing
#> -rR implicit staticglob
#> -rR second static
#> -rR -j4 wait
SRC = ./src/*.c
all: $(SRC) src/?.c src/[ac].h | ord/*
	@echo '$^|$+|$|'
missing: no-match*.z
	@echo '$^'
no-match*.z:;
implicit: src/x.o
%.o: %*.c
	@echo '$@|$^'
staticglob: %glob: src/x*.c
	@echo '$@|$^'
.SECONDEXPANSION:
second: $$(SRC) | ord/?
	@echo '$^|$|'
static: %: src/*.c
	@echo '$^'
wait: src/*.c .WAIT ord/*
	@echo '$^'
