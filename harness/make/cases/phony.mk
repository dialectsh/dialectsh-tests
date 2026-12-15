#! touch clean out
#>
#> all
.PHONY: clean force
clean:
	@echo cleaning
out: force
	@echo rebuilt out
force:
all: clean out
