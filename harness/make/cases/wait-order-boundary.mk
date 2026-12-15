# SPDX-License-Identifier: MIT
# A trailing normal barrier carries over only if a later normal prerequisite used it.
#> -sj3 all
#! rm -f ready
#> -sj3 all EXTRA=compile
#! rm -f ready
#> -sj3 effective
#! rm -f ready
#> -sj3 ordered
#! rm -f ready
#> -sj3 ordered EXTRA=compile
#! rm -f ready
#> -sj3 second
#! rm -f ready
#> -sj3 second EXTRA=compile

.SECONDEXPANSION:
.PHONY: all effective ordered second prepare compile audit
all: prepare .WAIT $(EXTRA) | audit
effective: prepare .WAIT compile .WAIT $(EXTRA) | audit
ordered: prepare .WAIT $(EXTRA) | .WAIT audit
second: prepare .WAIT $$(EXTRA) | audit
prepare: ; @sleep .3; touch ready
compile: ; @:
audit: ; @test -f ready && echo ready || echo early
