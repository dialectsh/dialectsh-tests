# .WAIT under -j: the prerequisites after it start when the ones before it are done; .NOTPARALLEL: t makes the
# prerequisites of t one after another; a .WAIT on what a prerequisite itself needs is not waited for
#> -j4
#> -j4 ser
#> -j4 mix
#> all mix
all: a b .WAIT c d
	@echo all
a: ; @sleep 0.3; echo a
b: ; @sleep 0.1; echo b
c: ; @echo c
d: ; @sleep 0.2; echo d
ser: p q r
	@echo ser
.NOTPARALLEL: ser
p: ; @sleep 0.3; echo p
q: ; @sleep 0.1; echo q
r: ; @echo r
mix: x .WAIT y
	@echo mix
x: y ; @echo x
y: ; @sleep 0.2; echo y

# Delay the entire build subtree. The shared input must still run for prepare.
#! echo debug >config
#> -j2 staged
#! echo debug >config
#> -j2 serialized
#> -j2 -k recover
staged: prepare .WAIT build
serialized: prepare build
.NOTPARALLEL: serialized
prepare: shared
	@sleep 0.2; echo release >config
build: obj
	@cat obj
obj: shared
	@cp config obj
.PHONY: shared
shared: ; @echo shared
recover: broken .WAIT next
broken: bad
bad: ; @false
next: leaf
leaf: ; @echo leaf

# Barriers apply to the prerequisites after stem substitution.
#! echo old >config
#> -j2 -s app.out
%.out: %.setup .WAIT %.compile
	@cat $*.compile
%.setup:
	@sleep 0.2; echo new >config; touch $@
%.compile:
	@cp config $@
#! echo old >config
#> -j2 -s lib.static
lib.static: %.static: %.setup .WAIT %.compile
	@cat $*.compile
#! echo old >config
#> -j2 -s first.ordered
%.ordered: %.setup | .WAIT %.compile
	@cat $*.compile
#> -sj2 t.repeat
%.repeat: %.a .WAIT %.b .WAIT %.a
	@echo done
%.a: ; @:
%.b: ; @:
.SECONDEXPANSION:
#! echo old >config
#> -j2 -s tool.second
%.second: %.setup .WAIT %.compile
	@cat $*.compile
#! echo old >config
#> -j2 -s second.ordered2
%.ordered2: %.setup | .WAIT %.compile
	@cat $*.compile

#> -sj2 t.mixed
%.mixed: %.a .WAIT %.b
	@echo done
t.mixed: t.b .WAIT t.a

#> -sj2 repeated
.NOTPARALLEL: repeated
repeated: p q p

#! echo old >config
#> -sj3 audited
audited: prepare .WAIT compile | audit
compile: ; @:
audit: ; @cat config
