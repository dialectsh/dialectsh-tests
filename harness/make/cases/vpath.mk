#! mkdir -p src other; touch src/a.c other/b.c
#>
vpath %.c src
VPATH = other
all: a.o b.o
%.o: %.c
	@echo $@ from $<
