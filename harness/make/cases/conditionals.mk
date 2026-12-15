#>
#> OS=mac
OS = linux
ifeq ($(OS),linux)
  FLAG = L
else ifeq ($(OS),mac)
  FLAG = M
else
  FLAG = ?
endif
ifdef FLAG
  HAS = yes
endif
ifneq "$(OS)" "linux"
  NOTLINUX = yes
endif
ifeq ($(strip $(EMPTY)),)
  EMPTYOK = yes
endif
all:
	@echo $(FLAG) $(HAS) [$(NOTLINUX)] $(EMPTYOK)
