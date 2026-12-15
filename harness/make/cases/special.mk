#>
#> -n
.SILENT: quiet
.IGNORE: ign
all: quiet ign
	echo all
quiet:
	echo quiet
ign:
	false
	echo after
