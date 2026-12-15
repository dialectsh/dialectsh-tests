# a recipe line killed by a signal: GNU names the signal, not 128+n; a line that exits 143 is still Error 143
#> term
#> kill9
#> exit143
#> hup
#> -k term kill9 exit143
#> -j2 term
#> -j2 hup
#> -j2 kill9
#> -j2 exit143
term:
	kill $$$$
kill9:
	sh -c 'kill -9 $$$$'
exit143:
	exit 143
hup:
	-kill -HUP $$$$
	echo after
	sh -c 'echo nested; kill -USR1 $$$$'
