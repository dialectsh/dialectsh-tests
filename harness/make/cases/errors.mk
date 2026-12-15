#>
#> -k
#> -i
#> ok
#> two three
all: one two three
	@echo all
one:
	@echo one; exit 3
two:
	-@false
	@echo two after
three:
	@echo three
ok:
	@echo fine
