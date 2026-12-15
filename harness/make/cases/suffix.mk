#! touch a.src b.src
#>
.SUFFIXES: .src .dst
.src.dst:
	@echo $< to $@ stem $*
all: a.dst b.dst
