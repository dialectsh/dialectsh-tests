#! mkdir sub; printf 'all:\n\t@echo sub $(MAKELEVEL) [$(X)] $$MAKELEVEL\n' > sub/Makefile
#>
#> -n
#> -s
#> --no-print-directory
#> -C sub
#> -k X=2
X = 1
all:
	$(MAKE) -C sub
	+@echo plus
	@echo top
