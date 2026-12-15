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
