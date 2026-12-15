#> -rR a.o
#! touch b.c
#> -rR b.o
# a terminal (::) pattern rule takes no prerequisite another implicit rule would make
%.o:: %.c;@echo terminal $<
%.c:;@touch $@
