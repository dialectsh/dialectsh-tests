# Every pattern is expanded before any included file is read, even when reading creates new matches.
#! printf '$(file >late.d,ORDER += late)\nORDER += maker\n' > maker.inc
#> -rR
-include maker.inc late*.d
all:
	@echo '$(ORDER)|$(MAKEFILE_LIST)'
