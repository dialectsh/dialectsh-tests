# an environment variable the makefile leaves alone is exported as it came; one it assigned, appended to or referenced is expanded
#! printf 'all:\n\t@printf "env=[%%s]\\n" "$$MYVAR"\n' > in1.mk
#! printf 'export MYVAR\nS:=$(shell printf %%s "$$MYVAR" > shout)\nall:\n\t@printf "env=[%%s]\\n" "$$MYVAR"; cat shout; echo\n' > in2.mk
#! printf 'all:\n\t@printf "env=[%%s]\\n" "$$LDFLAGS"\n' > in3.mk
#! printf 'X:=$(MYVAR)\nall:\n\t@printf "env=[%%s] X=[%%s]\\n" "$$MYVAR" "$(X)"\n' > in5.mk
#! printf 'MYVAR += x\nall:\n\t@printf "env=[%%s]\\n" "$$MYVAR"\n' > in6.mk
#! printf 'MYVAR = $$(HOME)\nall:\n\t@printf "env=[%%s]\\n" "$$MYVAR"\n' > in7.mk
all:
	@env MYVAR='a$$ORIGIN $$(shell echo PW>pwn)' $(MAKE) -s -f in1.mk; test -e pwn && echo pwn-created
	@env MYVAR='a$$ORIGIN $$(shell echo PW>pwn)' $(MAKE) -s -f in2.mk; test -e pwn && echo pwn-created
	@env LDFLAGS='-Wl,-rpath,$$ORIGIN' $(MAKE) -s -f in3.mk
	@env MYVAR='$$(error boom) $${x' $(MAKE) -s -f in1.mk
	@env MYVAR='e$$(HOME)' $(MAKE) -s -f in5.mk
	@env MYVAR='e$$(HOME)' $(MAKE) -s -f in6.mk
	@env MYVAR='e$$(HOME)' $(MAKE) -s -f in7.mk
	@env MYVAR='e$$(HOME)' $(MAKE) -s -e -f in1.mk
	@env MYVAR='e$$(HOME)' $(MAKE) -s -f in1.mk MYVAR='c$$$$HOME'
	@env MYVAR='e$$(HOME)' $(MAKE) -s -e -f in1.mk MYVAR='c$$$$HOME'
#> -s
