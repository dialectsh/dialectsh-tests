# remaking included makefiles: each one a rule can make is made first, then make starts again (MAKE_RESTARTS);
# a missing -include that cannot be made, or whose recipe fails, is dropped quietly; -n still remakes them
#> -n
#>
#>
#! sleep 1; touch gen.in
#>
#> T=1
#> T=1 -k
#> T=2
#> T=3
#> T=4
#> T=5
#> T=6
#> T=6 -k
#> T=7
#> T=8
#! mkdir sub; cp Makefile sub/; rm -f gen.mk
#> -C sub
#> -s -C sub --no-print-directory
all: ; @echo all X=$(X) restarts=$(MAKE_RESTARTS) $(origin MAKE_RESTARTS) env=$$MAKE_RESTARTS list=$(MAKEFILE_LIST)
include gen.mk
-include opt.mk fail.mk
gen.mk: gen.in
	@echo making $@
	echo 'X += $@' > $@
gen.in:
	touch $@
opt.mk:
	@echo making $@
	echo 'Y = 2' > $@
fail.mk: ; @echo making $@; false
ifeq ($(T),1)
include e.mk
e.mk: ; @echo e; false
endif
ifeq ($(T),2)
include f.mk
f.mk: ; @echo nothing
endif
ifeq ($(T),3)
%: ; @echo any $@
-include x.mk
endif
ifeq ($(T),4)
-include h.mk
%.mk: %.src ; cp $< $@
%.src: ; echo 'X = src' > $@
endif
ifeq ($(T),5)
include k.mk
k.mk:: ; echo 'X = k' > $@
endif
ifeq ($(T),6)
include e.mk g.mk
e.mk: ; @echo e; false
g.mk: ; echo 'X = g' > $@
endif
ifeq ($(T),7)
-include i.mk
.PHONY: i.mk
i.mk: ; @echo phony i
endif
ifeq ($(T),8)
include nothere.mk g.mk
g.mk: ; echo 'X = g' > $@
endif
