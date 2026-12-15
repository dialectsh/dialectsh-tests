#> -j2 'LDFLAGS=-Wl,-rpath,$$ORIGIN $(MAKELEVEL)'
all:
	@$(MAKE) --no-print-directory nested
nested:
	@$(MAKE) --no-print-directory leaf
nested leaf: show
show:
	@printf '%s\n' '$(MAKEOVERRIDES)' '$(value LDFLAGS)' '$(LDFLAGS)'

#> ROOT=/opt 'PREFIX:=$(ROOT)/tools' recurse
recurse:
	@$(MAKE) --no-print-directory prefix
prefix:
	@echo '$(PREFIX)'

#> ROOT=/opt 'X:=$(ROOT)' 'X+=tools' append
append:
	@echo 'outer=$(X)'
	@$(MAKE) --no-print-directory inner
inner:
	@echo 'inner=$(X)'

#> -s V=1 'X:::=v$(V)' flavor
#> -s 'X!=echo 1' flavor
flavor: ; @echo '$(X) $(flavor X)'

#> -s 'X:=$(CC)' 'CC?=clang' defaults
defaults: ; @echo '$(CC) [$(X)]'

#! mkdir sub; echo parent >version; echo original >sub/version
#> -s -C sub -f ../Makefile 'X:=$(file >version,new)' paths
paths: ; @cat ../version version

#> -s 'LDFLAGS:::=-Wl,-rpath,$$ORIGIN' link
#> -s 'LDFLAGS=-Wl,-rpath,$$ORIGIN' link
link: ; @$(MAKE) -s link-child 'LDFLAGS+=-lm'
link-child: ; @echo '$(LDFLAGS)'
