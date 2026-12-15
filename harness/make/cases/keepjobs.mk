#> -k -j2
#> -j2 b
all: a b
a:
	@false
b:
	@sleep 0.2; echo b
