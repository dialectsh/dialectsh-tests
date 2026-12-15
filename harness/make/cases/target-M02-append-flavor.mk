# SPDX-License-Identifier: MIT
#> -rR all
V := x
all: V += y
all:;@echo $(flavor V)
