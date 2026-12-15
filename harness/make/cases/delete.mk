#>
#! ls > list
.DELETE_ON_ERROR:
all: out
out:
	@echo partial > $@; false
