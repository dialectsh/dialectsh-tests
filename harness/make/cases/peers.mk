# pattern rules with several targets: only the ones asked for decide a run; GNU's warning for a peer the recipe did
# not make; intermediate files (also a peer nothing names) are removed; a chain ending in a rule without
# prerequisites leaves an existing goal alone; $(dir) without arguments is a variable
#> q.x
#> q.y
#! rm -f q.x q.y q.z; touch q.y
#> q.x
#> foo.h
#> link
#! touch link
#> link
#> d/f.out dir=d
%.x %.y %.z: ; touch $*.x
%.h %.c: %.in ; touch $*.h ; touch $*.c
%.o: %.c %.h ; echo $+ >$@
%.in: ; touch $@
link: link.q ; @echo link
%.q: %.r ; @echo q
%.r: ; @echo r
$(dir)/f.out: ; @echo $@ in [$(dir)]
.PHONY: d/f.out
