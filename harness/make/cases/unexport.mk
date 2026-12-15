# unexport with an assignment, globally and per target (inherited by prerequisites); a bare unexport keeps what
# was exported by name; `export export = 1` sets the variable named export; override += per target wins
#> all
#> all mid=unexport
#> all base=export mid=unexport
#> ov
#> ov FOO=c
unexport GONE = set
export KEPT = kept
export
unexport
export export = 1
all: mid
mid: base
ifeq ($(mid),unexport)
mid: unexport HELLO = mid
else
mid: HELLO = mid
endif
ifeq ($(base),export)
base: export HELLO = base
endif
all mid base: ; @echo $@ make=$(HELLO) shell=$$HELLO gone=$$GONE kept=$$KEPT x=$(export)
ov: override FOO += f1
ov: FOO += f2
ov: ; @echo $(FOO)
