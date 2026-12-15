# "Entering directory" comes before make's first output or command, and not at all (nor "Leaving") when there is
# none: a silent bare ':' line runs nothing; .SILENT: with no prerequisites says nothing of goals up to date
#> -w quiet
#> -w quiet2
#> -w true
#> -w -j2 quiet true
#> -w info
#> sub
#> sub2
#> -w uptodate
quiet: ; @:
quiet2:
	@:
	@:
true: ; @true
info: ; @: $(info hi)
sub: ; @$(MAKE) -f Makefile quiet
sub2: ; @$(MAKE) -f Makefile true
uptodate: ;
.SILENT:
