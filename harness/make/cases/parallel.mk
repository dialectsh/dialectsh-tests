#> -j4
#> -j4
all: a b c
	@echo all
a b c:
	@sleep 0.1; touch $@
