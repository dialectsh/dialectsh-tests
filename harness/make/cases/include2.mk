# includes: an optional makefile that cannot be made says nothing, and what it needed is tried again for a goal
# (the message names the new parent); a missing one is named before the first error; -I- drops the directories
# before it; one found in an -I directory goes by that path
#>
#> other
#! mkdir -p d1 d2; echo 'X = d1' >d1/inc.mk; echo 'X = d2' >d2/inc.mk
#> -f in.mk -Id1 -Id2
#> -f in.mk -Id1 -I- -Id2
#> -f miss.mk
#! printf 'include none.mk\nnone.mk: dep ; touch $@\nall:;\n' >miss.mk
#> -f miss.mk
#! printf 'include inc.mk\ninc.mk: ; @echo would remake\n$(info $(X) $(MAKEFILE_LIST))\nall:;@:\n' >in.mk
-include opt.mk
opt.mk: nosuch ; @echo no
all: ; @echo all
other: nosuch
