# define with a comment after the operator; :::= keeps one level of $; an @ before a multi-line variable silences
# all its lines; .VARIABLES; a bad reference is reported at the line that set the variable; a name with a blank
#> all
#> bad
#> -f blank.mk
#! printf 'x y = 1\nall:;\n' >blank.mk
define cond ?= # a comment
@echo first
endef
D = x$$$$y
P :::= $(D)
define TWO
echo one
echo two
endef
X := $(sort $(filter TWO P,$(.VARIABLES)))
all:
	@$(TWO)
	$(cond)
	@echo '$(P)' $(X)
B = $(oops

bad: ; @echo $(B)
