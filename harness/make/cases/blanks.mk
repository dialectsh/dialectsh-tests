# blanks kept or dropped by functions as GNU does (t/gen seed make 280): patsubst without % and wordlist keep them,
# a condition of if/and/or loses its outer blanks before it is expanded
#>
E =
S := $(subst x, ,x)
X := $(subst x, ,xxaxxcaxx)
all: Makefile
	@echo "[$(patsubst a,x%,$? $(call Q,-O2 1 2 3,x))]"
	@echo "[$(patsubst a,x%,a  b )]" "[$(suffix  a.c  b )]" "[$(subst a,%.o,-O2)]" "[$(patsubst %,x%, a   b  )]"
	@echo "[$(addsuffix .x, a  b )]" "[$(dir  a  b )]" "[$(notdir  a/b  c )]" "[$(basename  a.c  )]" "[$(sort  b  a )]"
	@echo "[$(foreach i, a  b ,$i )]" "[$(join  a  b , c )]" "[$(word 1, a  b )]" "[$(wordlist 1,2, a  b c)]" "[$(addprefix x, a  b )]"
	@echo "[$(X:a=b)]" "[$(X:%a=%b)]" "[$(patsubst a,b,$X)]" "[$(patsubst ca,b,$X)]" "[$(wordlist 2,3,$X)]" "[$(wordlist 2,5,$X)]" "[$(X:=.o)]"
	@echo "[$(or $(E) ,y)] [$(and $(E) ,y)] [$(if $(E) ,y,n)] [$(and  a , b )] [$(or  , b )] [$(if  a , b , c )]"
	@echo "[$(if $(value B) $(Q),y,n)] [$(if $(S),y,n)] [$(or $(S),z)] [$(and $(S),z)] [$(and $(value B) $(Q),y)]"
