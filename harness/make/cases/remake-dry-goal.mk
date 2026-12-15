# Explicit makefile goals keep -n, including their prerequisites. Other makefile
# remakes run normally, even when they first need an explicitly named makefile.
#! echo MODE=seed >seed.mk; echo MODE=local >local.mk; touch -d yesterday local.mk; echo MODE=default >defaults.mk
#> -n local.mk
#! cat local.mk >snapshot; printf 'show:;@cat snapshot\n' >check.mk
#> -f check.mk
#! echo MODE=local >local.mk; touch -d yesterday local.mk
#> -n all
#! cat local.mk >snapshot
#> -f check.mk
#! printf 'all:;@echo child >>child.log\n' >child.mk; echo MODE=local >local.mk; touch -d yesterday local.mk
#> -n local.mk RECURSE=1
#! cat local.mk plus.log child.log >snapshot
#> -f check.mk
#! rm defaults.mk; echo MODE=local >local.mk; touch -d yesterday local.mk; echo MODE=seed >seed.mk
#> -n local.mk
#! cat local.mk >snapshot; test ! -e defaults.mk && echo prerequisite-dry >>snapshot
#> -f check.mk
#! echo MODE=default >defaults.mk; echo MODE=local >local.mk; touch -d yesterday local.mk; echo OTHER=local >other.mk; touch -d '2 days ago' other.mk
#> -n local.mk DEPEND=1
#! cat local.mk other.mk >snapshot
#> -f check.mk
all: ; @echo made
include $(if $(DEPEND),other.mk) local.mk
local.mk: defaults.mk
	cp defaults.mk local.mk
ifeq ($(RECURSE),1)
	+@echo plus >>plus.log
	@$(MAKE) --no-print-directory -f child.mk
endif
defaults.mk: seed.mk
	cp seed.mk defaults.mk
other.mk: local.mk
	echo OTHER=updated >other.mk
