# SPDX-License-Identifier: MIT
#> -rR all
all: V := x
all: V += $@
all:;@echo $(V)
