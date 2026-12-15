# -q: no recipe runs but + and $(MAKE) lines; status 1 at the first target that is not up to date. -t: touch what is
# not up to date (+ lines still run, phony targets are not touched)
#> -q
#> -q out
#> -q ph
#> -t
#> -q out
#> -q
#> -t ph
#! sleep 1; touch in
#> -t out
#> -ts out
#> -q up
#! rm in
#> -q in
#> -t in
#> -q nonexist
#> -qk nonexist
#> -t
#> -t -j3
#! rm out
#> -q -j2
#> --question out
#> --touch out
#> -q plus
all: out sub
	@echo all
out: in
	@echo making out
	cp in out
in:
	echo hi > in
sub:
	+@echo plus line
	$(MAKE) -f /dev/null nothing || true
	@echo sub normal
.PHONY: sub ph
ph: ; @echo phony
up: in ; @echo up
nothing: ; @:
plus: ; +@echo "[$(MAKEFLAGS)]"
