# Each pattern is sorted separately; matches containing spaces remain single names.
#! mkdir -p deps/z deps/a; printf 'ORDER += b\n' > deps/b.d; printf 'ORDER += a\n' > deps/a.d; printf 'ORDER += hidden\n' > deps/.hidden.d; printf 'ORDER += space\n' > 'deps/two words.d'; printf 'ORDER += z\n' > deps/z/z.inc; printf 'ORDER += a\n' > deps/a/a.inc; printf 'ORDER += literal\n' > 'literal*.inc'
#> -rR FILES='deps/*.d'
#> -rR FILES='deps/?.d deps/[ab].d'
#> -rR FILES='deps/z/*.inc deps/a/*.inc'
#> -rR FILES='deps/b.d deps/*.d deps/b.d'
#> -rR FILES='deps/.*.d'
#> -rR FILES='literal\*.inc'
#> -rR FILES='deps/*.d absent*.d' MODE=optional
#> -rR FILES='absent?.d absent[ab].d' MODE=silent
#> -rR FILES='absent*.d'
#> -rR FILES='absent?.d'
#> -rR FILES='absent[ab].d'
# Wildcards are expanded before -I directory lookup.
#! mkdir incdir; printf 'ORDER += search\n' > incdir/search.d
#> -rR -Iincdir FILES='search*.d'
ifeq ($(MODE),optional)
-include $(FILES)
else ifeq ($(MODE),silent)
sinclude $(FILES)
else
include $(FILES)
endif
all:
	@echo '$(ORDER)|$(MAKEFILE_LIST)'
