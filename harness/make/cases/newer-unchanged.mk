#! touch -t 202001010000 old; touch -t 202101010000 out; touch new
#>
#> -n
# $? leaves out a prerequisite whose recipe ran without changing it (old, through FORCE); -n counts it as remade
out: old new
	@echo $?
old: FORCE
	@true
.PHONY: FORCE
