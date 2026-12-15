# generated dependency files: -include of the compiler's .d files (-MMD -MP), and include of %.d files a rule makes
#! printf '#include "h.h"\nint main(void){return f();}\n' > a.c; printf '#include "h.h"\nint f(void){return H;}\n' > b.c; printf 'int f(void);\n#define H 0\n' > h.h
#>
#>
#! sleep 1; echo '#define H2 0' >> h.h
#> -j4
#! rm h.h; printf 'int f(void);\n#define H 0\n' > b.h; sed -i s/h.h/b.h/ a.c b.c
#>
#> clean
#> OLD=1 -n
#> OLD=1
#! sleep 1; touch b.c
#> OLD=1
#! rm b.d
#> OLD=1 -j4 prog
#> OLD=1 clean
SRCS = a.c b.c
OBJS = $(SRCS:.c=.o)
prog: $(OBJS)
	$(CC) -o $@ $^
ifeq ($(OLD),)
%.o: %.c
	$(CC) -MMD -MP -c -o $@ $<
-include $(OBJS:.o=.d)
else
%.d: %.c
	@echo deps for $<
	$(CC) -MM $< > $@
ifneq ($(MAKECMDGOALS),clean)
include $(SRCS:.c=.d)
endif
endif
clean: ; rm -f prog $(OBJS) $(SRCS:.c=.d)
