# SPDX-License-Identifier: MIT
#> -rR all
#> -rR all V=command
#> -rR all V:=command
#> -rR all V=command OV=command
# Global overrides do not outrank a nearer target or pattern scope.
override V = global
override OV = global
all: V = local
all: override OV = local-override
all: child pattern.o
all:;@echo 'all:$(V):$(origin V):$(OV):$(origin OV)'
child:;@echo 'child:$(V):$(origin V):$(OV):$(origin OV)'
%.o: V = pattern
%.o: OV = pattern
pattern.o: grandchild
pattern.o:;@echo 'pattern:$(V):$(origin V):$(OV):$(origin OV)'
grandchild:;@echo 'grandchild:$(V):$(origin V):$(OV):$(origin OV)'
