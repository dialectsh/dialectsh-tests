#> -rR
# .ONESHELL with a SHELL that is no POSIX shell: only the first line loses its @ - + prefix
.ONESHELL:
SHELL = /usr/bin/python3
.SHELLFLAGS = -c
all:
	@print("""
	@data
	  indented""")
