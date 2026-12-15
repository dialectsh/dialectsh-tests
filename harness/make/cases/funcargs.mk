# function arguments: integers of any size in intcmp; GNU's words for a bad number, at the line that set the
# variable; let's last name takes the rest as written; \% in a pattern is a plain %; a variable that runs $(shell)
# is not expanded again for that shell's environment; under -e an environment variable the makefile sets is an
# "environment override", one it leaves is "environment"
#> all
#> e1
#> e2
#> e3
#> e4
#> -e orig
#> sh
huge = 88578899567784990406395275259927340310255679132572554903717612606814270
all: ; @echo [$(intcmp $(huge),-$(huge),lt,eq,gt)] [$(intcmp 007,7)] [$(intcmp -0,0)] [$(let a b,  1  2  3 ,$a+$b+)] [$(filter a\%b %.c,a%b axb x.c)] [$(patsubst %.c,\%%.o,x.c)]
W = $(word $x,a b)
e1: ; @echo $(W)
e2: ; @echo $(word 9999999999999999999999,a b)
e3: ; @echo $(wordlist 1,-1,a b)
e4: ; @echo $(foreach x,y)
HOME = mine
orig: ; @echo $(origin HOME) $(origin PATH) $(HOME)
export HI = $(shell echo hi $$HI)
sh: ; @echo $$HI
