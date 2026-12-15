#>
#>
#! touch dir
out: in | dir
	@echo out; touch out
in:
	@touch in
dir:
	@echo dir
