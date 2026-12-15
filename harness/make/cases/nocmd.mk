# a line without shell syntax whose command cannot be found or run: make's own message, Error 127 (a missing
# compiler); -i and -k go on
#> a
#> -j2 a
#> c
#> f
#> -j2 f
#> -k a f ok
#> -i a ok
a:
	nosuchcmd-dsh -x y
c:
	./Makefile arg
f:
	nosuch/cmd
ok:
	@echo ok
