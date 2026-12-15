# .POSIX: POSIX's default CC, CFLAGS, FC, FFLAGS where make's own defaults still stand, and .SHELLFLAGS -ec
#> all
#> all CC=x
#> all CFLAGS=-g
#> x
CC ?= gcc
.POSIX:
all:
	@echo "[$(CC)] [$(CFLAGS)] [$(FC)] [$(FFLAGS)] $(.SHELLFLAGS) $(origin CC) $(origin .SHELLFLAGS)"
x:
	@false; echo no
	@echo yes
