#! touch -d 2000-01-01 o5 o6; touch -d 2001-01-01 in
#> -rR o5
#> -rR o6
#> -rR o7
# double-colon rules: each against the time the target had before any ran; one without prerequisites does not
# make the others up to date; one without a recipe still needs its prerequisites
o5:: in;@touch o5
o5:: in;@echo $?
o6::;@touch o6
o6:: in;@echo second
o7:: missing
o7::;@echo BAD
