# SPDX-License-Identifier: MIT
#> -rR a.o b.o
# Every target and pattern has its own assignment flavor and read-time context.
X = early
a.o: V := first
b.o: V := second
a.o b.o: V += $(V) $(X) $@
%.o: P := base
%.o: P += $(X) $@
%.o: SNAP := $(P)
X = late
a.o b.o:;@echo '$@:$(V):$(flavor V):$(P):$(flavor P):$(SNAP)'
