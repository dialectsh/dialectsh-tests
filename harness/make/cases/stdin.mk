# -f - reads the makefile from standard input (also with other -f files, and twice is an error); a further -f
# file that is missing is said at once and made like a missing include; -E is --eval
#> --no-print-directory one
#> --no-print-directory two
#> --no-print-directory three
#> -f Makefile -f extra.mk -E 'X = ev' four
one: ; @printf 'x:;@echo from stdin\n' | $(MAKE) -f - x
two: ; @printf 'x:;@echo $$@ $(words $$(MAKEFILE_LIST))\n' | $(MAKE) -f Makefile -f- x
three: ; @printf 'x:;@echo no\n' | $(MAKE) -f- -f -
extra.mk: ; @echo 'Y = made' >$@
four: ; @echo four $(X) $(Y)
