#> all
#> -j2 all
#> -j2 quoted
SHELL := /usr/bin/env bash
all:
	@echo ok
quoted: SHELL := /usr/bin/env 'LABEL=two words' bash
quoted: .SHELLFLAGS := -ec
quoted:
	@echo "$$LABEL" $(shell echo "$$LABEL")
