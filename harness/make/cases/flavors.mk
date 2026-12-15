#>
#> X=cmd
#> -e
A = $(B)
B = b1
C := $(B)
B = b2
D ?= d
D ?= e
E = e1
E += e2
F := f1
F += $(B)
X = file
override O = ov
export EXP = exported
HOME = mine
all:
	@echo $(A) $(C) $(D) $(E) $(F) $(X) $(O)
	@echo $$EXP $$X $$HOME
