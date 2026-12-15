#>
#> prog-b
PROGS = a b
define PROG_template
prog-$(1):
	@echo building $(1) with $$@
ALL += prog-$(1)
endef
$(foreach p,$(PROGS),$(eval $(call PROG_template,$(p))))
all: $(ALL)
	@echo done: $(ALL)
