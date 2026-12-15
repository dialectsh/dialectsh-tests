# SPDX-License-Identifier: MIT
#> -rR all
# Local appends retain the inherited value's expansion rules, but have their own flavor.
V := $$(literal)
R = $(X)
FN = before $(1)
X = early
all: V += $(X)
all: V += tail
all: R += $(X)
all: FN += after $(1)
all: SNAP := $(V)
all: child pattern.o simple
all:;@echo 'all:$(V):$(flavor V):$(value V):$(SNAP):$(R):$(call FN,arg)'
child: V += child
child:;@echo 'child:$(V):$(flavor V):$(value V)'
%.o: V += pattern
pattern.o:;@echo 'pattern:$(V):$(flavor V):$(value V)'
simple: V := base
simple: V += $(X) $@
simple: V += $(V)
simple:;@echo 'simple:$(V):$(flavor V)'
X = late
literal = expanded
