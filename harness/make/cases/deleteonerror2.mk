#! echo KEEP > out
#> -rR -B out
#> -rR grp
#> -rR changed
#> -rR -j2 -B out
#> -rR show
# .DELETE_ON_ERROR: only a target its recipe changed goes; a group's members all go (GNU)
.DELETE_ON_ERROR:
out:;@false
a b &:;@touch a b; false
grp: a b
changed:;@echo x > changed; false
show:;@for f in out a b changed; do test -e $$f && echo $$f; done; true
