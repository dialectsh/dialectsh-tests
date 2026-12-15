#>
A != echo bang
B := $(shell printf 'x\ny\n')
C = $(shell exit 3)$(.SHELLSTATUS)
all:
	@echo $(A) $(B) $(C)
