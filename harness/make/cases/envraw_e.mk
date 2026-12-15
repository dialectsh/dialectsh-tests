# -e keeps an environment value as it came when the makefile assigns the variable; the caller's SHELL reaches the recipe, whatever SHELL make runs it with
#! printf 'LDFLAGS = -g\nall:\n\t@echo "$$LDFLAGS"\n' > in1.mk
#! printf 'all:\n\t@echo "[$$SHELL] [$(SHELL)]"; echo "$(shell printenv SHELL)"\n' > in2.mk
#! printf 'export SHELL := /bin/sh\nall:\n\t@echo "[$$SHELL]"\n' > in3.mk
#! printf 'SHELL := /bin/sh\nall:\n\t@echo "[$$SHELL]"\n' > in4.mk
#! printf 'unexport SHELL\nall:\n\t@echo "[$$SHELL]"\n' > in5.mk
all:
	@env LDFLAGS='-Wl,-rpath,$$ORIGIN' $(MAKE) -s -e -f in1.mk
	@env LDFLAGS='-Wl,-rpath,$$ORIGIN' $(MAKE) -s -f in1.mk
	@env SHELL=/bin/bash $(MAKE) -s -f in2.mk
	@env SHELL=/bin/bash $(MAKE) -s -f in3.mk
	@env SHELL=/bin/bash $(MAKE) -s -f in4.mk
	@env SHELL=/bin/bash $(MAKE) -s -f in5.mk
#> -s
