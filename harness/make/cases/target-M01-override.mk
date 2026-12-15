# SPDX-License-Identifier: MIT
#> -rR all
override V = global
all: V = local
all:;@echo $(V)
