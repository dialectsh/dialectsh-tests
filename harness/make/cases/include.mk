#! printf 'INC = included\n' > inc.mk
#>
include inc.mk
-include nothere.mk
sinclude nothere2.mk
all:
	@echo $(INC) $(words $(MAKEFILE_LIST))
