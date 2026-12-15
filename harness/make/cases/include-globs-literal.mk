# Literal include patterns: all matches are read, and zero matches retain the pattern.
#! printf 'ORDER += z\n' > z.d; printf 'ORDER += a\n' > a.d
#> -rR
#> -rR MODE=optional
#> -rR MODE=silent
#! rm a.d z.d
#> -rR MODE=optional
#> -rR MODE=silent
#> -rR
ifeq ($(MODE),optional)
-include *.d
else ifeq ($(MODE),silent)
sinclude *.d
else
include *.d
endif
all:
	@echo '$(ORDER)|$(MAKEFILE_LIST)'
