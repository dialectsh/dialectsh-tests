#>
#> bad
$(info reading $(words a b))
$(warning careful)
X = $(error stop here)
all:
	@echo ok
bad:
	@echo $(X)
