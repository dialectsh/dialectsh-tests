# MAKEFLAGS set in the makefile: its options apply and it reads back in GNU's form; MAKEOVERRIDES carries the
# command line's variables down, and a makefile may add to it
#> A=1 B+=2
#> -k A=1
#> -e A=1
#> -R
MAKEFLAGS += -s --no-print-directory
$(info [$(MAKEFLAGS)] [$(MAKEOVERRIDES)] [$(MFLAGS)])
MAKEOVERRIDES += C=3
ifeq ($(MAKELEVEL),0)
all: ; @$(MAKE) -f $(firstword $(MAKEFILE_LIST)) sub
else
all: ;
endif
sub: ; @echo sub: A=$(A) B=$(B) C=$(C) [$$MAKEFLAGS] [$(origin CC)]
