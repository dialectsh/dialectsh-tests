# SPDX-License-Identifier: MIT
#! printf '%s\n' 'out: \' ' h1 \' '  h2' 'h1:' 'h2:' 'h1:' > deps.mk
#! printf 'odd]]name:\n' > bracket.mk
#! printf 'plain: h1\r\nh1:\r\n' > crlf.mk
#! printf 'last: h1' > no-newline.mk
#! printf 'only:\n' > empty.mk
#! printf '%s\n' 'other: \#hash' '\#hash:' > escaped.mk
#> -rR all
#> -rR mixed
#> -rR mixed-after
#> -rR empty-reset
#> -rR -f deps.mk -f Makefile goal
#> -rR second
#> -rR default-reset
#> -rR escaped
#> -rR -f bracket.mk odd]]name
#> -rR -f crlf.mk plain
#> -rR -f no-newline.mk last
ifeq ($(MAKECMDGOALS),mixed)
h1::
endif
include deps.mk
ifeq ($(MAKECMDGOALS),mixed-after)
h1::
endif
out:;@echo 'out:$+:$<:$(MAKEFILE_LIST)'
h1 h2:;@echo '$@'
all: out
.PHONY: all goal
goal:;@echo goal
ifeq ($(MAKECMDGOALS),second)
.SECONDEXPANSION:
include deps.mk
second: out
endif
ifeq ($(MAKECMDGOALS),default-reset)
.DEFAULT_GOAL =
include deps.mk
default-reset:;@echo 'default:$(.DEFAULT_GOAL)'
endif
ifeq ($(MAKECMDGOALS),escaped)
# An escaped file name selects the full compiler.
include escaped.mk
escaped: other
	@echo escaped
endif
ifeq ($(MAKECMDGOALS),empty-reset)
include empty.mk
.DEFAULT_GOAL =
include empty.mk
empty-reset:;@echo 'default:$(.DEFAULT_GOAL)'
endif
