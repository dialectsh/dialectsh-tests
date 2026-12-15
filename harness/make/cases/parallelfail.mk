#> -j4
all: ok bad
.PHONY: all ok bad
ok:
	@sleep 0.3; echo ok done
bad:
	@echo failing; false
