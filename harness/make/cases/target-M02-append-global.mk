# SPDX-License-Identifier: MIT
#> -rR all
V := x
all: V += $(V)
all:;@echo $(V)
