# .RECIPEPREFIX: lines that start with it are recipe lines, also in $(eval) and back to a tab when emptied
#>
#> two three
.RECIPEPREFIX = >
all:
>@echo all with $(.RECIPEPREFIX)
>@echo second \
>line
define R
two:
>@echo two from eval
endef
$(eval $(R))
.RECIPEPREFIX =
three:
	@echo three with a tab
