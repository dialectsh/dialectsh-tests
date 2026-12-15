#>
#> -n
define GREET
@echo hello $(1)
@echo bye
endef
define two-lines :=
a
b
endef
all:
	$(call GREET,world)
	@echo $(words $(two-lines))
