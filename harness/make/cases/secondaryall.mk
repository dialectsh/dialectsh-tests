#! echo x > a.src; sleep 0.05; echo x > a.out
#> -rR a.out
#> -rR a.out
# a bare .SECONDARY: a missing intermediate file is not remade when what needs it is up to date
.SECONDARY:
%.out: %.mid;@echo rebuild; cp $< $@
%.mid: %.src;@cp $< $@
