# SPDX-License-Identifier: MIT
#> -rR all
X = one
all: V := base
all: V += $(X)
X = two
all:;@echo $(V)
