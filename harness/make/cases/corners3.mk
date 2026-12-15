# corners found by a QA run: function arguments as written, $(shell) and != output, $(sort) order, private, override
# and export, $(call) of value/origin, the automatic variables' origin, flavor and value, $* without suffix rules, -w
#! touch 'a b'
#> -r
#> -r V=cli
#> -r --no-print-directory -w
#> -r --eval '$$(intcmp x)'
private P = p
V0 = x
a1: private V0 ?= y
override V = x
T = t
all: override T += u
all: L := local
$(info <$(patsubst ,x,a)> <$(patsubst a ,b,a)> <$(patsubst a, b,a)> <$(patsubst %.c, %.o,a.c b.c)> <$(wildcard a\ b)>)
$(info <$(shell printf "a\n\n")> <$(shell printf "a\r\nb\r\n")>)
X != printf "a\n\n"
$(info <$X> <$(sort é a b ab a~ B)>)
$(info <$(origin @)> <$(origin %F)> <$(value @D)> <$(flavor <F)> <$(origin |D)>)
all: o.o
	@echo "<$(P)> <$(V0)> <$(origin T)> <$${V-unset}>"
	@echo "<$(call value,L)> <$(call origin,T)> <$(call flavor,L)> <$(value @)> <$(flavor @)> <$(|D)>"
o.o:;@echo '<$*> <$(*D)> <$(*F)>'
