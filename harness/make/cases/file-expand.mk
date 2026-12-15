# Read the destination during expansion, then check it again after an error.
#! echo 'version = 1.0' > version.txt
#> bump
#> release
#> show
bump:
	$(file >version.txt,$(subst 1.0,1.1,$(file <version.txt)))
	@cat version.txt
release:
	$(file >version.txt,$(error VERSION is required))
	@:
show:
	@cat version.txt
#! mkdir template
#> missing
#> bad-open
#> bad-read
#> show
missing:
	@echo '[$(file <absent)]'
bad-open:
	@echo '$(file <version.txt/child)'
bad-read:
	$(file >version.txt,$(file <template))
	@echo built
#! head -c 8192 /dev/zero | tr '\0' x >input
#> bad-write
bad-write:
	$(file >/dev/full,$(file <input))
	@echo built
