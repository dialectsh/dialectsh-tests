#> -rR
# GNU folds non-recipe continuations while reading a define, before expansion or eval.
define X
a\
b
endef
define SIMPLE :=
a  \
   b\
\
 c
endef
define PAIRED
a\\
b
endef
define ODD
a\\\
b
endef
define COMMENT
x\
 # kept as variable text
endef
define RULE
./made: \
 ./dep
	@echo '$$@|$$^'
endef
$(eval $(RULE))
define NESTED
define INNER
x\
 y
endef
endef
$(eval $(NESTED))
all: made
	@printf '%s\n' '$(X)' '$(SIMPLE)' '$(value PAIRED)' '$(value ODD)' '$(COMMENT)' '$(INNER)'
dep:;
.DEFAULT_GOAL := all
