# SPDX-License-Identifier: MIT
#> -rR all
#> -rR all V=command
#> -rR all V:=command
V := global
X = early
all: blocked ordinary.o
all:;@echo 'all:$(V):$(flavor V):$(origin V)'
blocked: override V += $(X)
blocked: V := ignored
blocked: V += ignored
blocked:;@echo 'blocked:$(V):$(flavor V):$(origin V):$(value V)'
%.o: V += $(X)
ordinary.o:;@echo 'pattern:$(V):$(flavor V):$(origin V):$(value V)'
X = late
