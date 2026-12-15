# grouped targets: a &: rule, and a pattern rule with several targets, run their recipe once for all of them;
# $@ is the member found out of date first
#>
#>
#! rm a.h
#>
#! sleep 1; touch a.in
#> -j4 use
#> x y
#> two
#! rm p.tab.c
#> two
#> -j3 two
#! rm p.tab.h; touch p.tab.c
#> -j3 two
all: a.h a.c use
	@echo all
use: a.c b.out
	@echo use $^
a.c a.h &: a.in
	@echo gen $@ from $<; touch a.c a.h
b.out b.log&: a.in a.c ; @echo $@; touch b.out b.log
a.in: ; touch $@
x y: ; @echo separate $@
%.tab.c %.tab.h: %.y
	@echo [$@] [$*] from $<; touch $*.tab.c $*.tab.h
p.y:
	@touch $@
two: p.tab.h p.tab.c
	@echo two $^
