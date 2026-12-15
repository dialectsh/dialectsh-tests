#>
OBJS = foo.o bar.o
all: $(OBJS)
$(OBJS): %.o: %.c
	@echo $@ from $< stem $*
%.c:
	@echo make $@
