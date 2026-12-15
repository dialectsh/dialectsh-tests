# .SECONDEXPANSION: the prerequisites of later rules are expanded again with $@ $* $^ $+ $< of the target; in pattern
# and static pattern rules each word's first % is the stem before that, and a part with a % gets the target's directory
#! mkdir -p x sub
#> T=1 x/y.o sub/z.p w.out s1.o s2.o
#> T=1 -n all
#> T=2 z.p y.q sub/y.q w.r sub/w.r s1.o
#> T=3 sub/z.p sub/z.q sub/z.t sub/z.v
ifeq ($(T),1)
A = early
all: $$(A) b1 | $$(@D)/dir
	@echo all: $^ order: $|
.SECONDEXPANSION:
A = late
x/y.o: $$(@D)/dir $$(@F).src
	@echo $@: $^ stem=[$*]
x/y.o: more $$^ $$+ $$<
x/dir y.o.src more early late b1 x/y.o.src: ; @:
%.p: $$*.q $$(addsuffix /%.r,d1 d2) | $$(@D)
	@echo $@: $^ order $| stem $*
sub/z.q d1/sub/z.r d2/sub/z.r sub/d1/z.r sub/d2/z.r: ; @:
sub/z.p: B = tv
w.out: $$(B)
	@echo $@: $^
w.out: B = bee
bee: ; @:
OBJS = s1.o s2.o
$(OBJS): %.o: $$*.c $$(patsubst %,%.h,$$*)
	@echo $@: $^
s1.c s2.c s1.h s2.h: ; @:
/dir ./dir: ; @:
sub: ; @:
endif
ifeq ($(T),2)
.SECONDEXPANSION:
%.p: $$(patsubst %,%.h,$$*) x$$(firstword %.a %.b)
	@echo $@: $^
%.q: $$(subst A,%,A.c)
	@echo $@: $^
%.r: %.$$(firstword c d)
	@echo $@: $^
s1.o s2.o: %.o: $$(subst A,%,A.c) $$(firstword %.a %.b)
	@echo $@: $^
%.c %.h %.a %.b %.d: ; @echo [$@]
endif
ifeq ($(T),3)
.SECONDEXPANSION:
%.p: $$(addsuffix .x,$$*) $$(addsuffix /%.r,d1) a/b
	@echo $@: $^
%.q: $$(addsuffix /%.r,d1 d2) $$(addsuffix .x,$$*)
	@echo $@: $^
%.t: $$(firstword %.r) %.y
	@echo $@: $^
%.v: $$(word 2,%.a b.%)
	@echo $@: $^
z.p z.q z.t z.v: ; @:
sub/z.x sub/d1/z.r d1/z.r a/b sub/a/b sub/d2/z.r sub/z.r sub/z.y sub/b.z  sub/z.a: ; @:
endif
