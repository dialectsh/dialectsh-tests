# Recheck an earlier dot in PATH for automatic entries only.
PATH=.:/usr/bin
uname
printf '#!/bin/sh\necho local\n' >uname
command -v uname
chmod +x uname
type uname
command -v uname
command -V uname
type -P uname
type -aP uname
mkdir sub
cd sub
command -v uname
uname
cd ..
uname
cd sub
type uname
command -V uname
hash -t uname
cd ..
hash -r
uname
cd sub
command -v uname
type -P uname
cd ..
hash -p /usr/bin/uname uname
type uname
command -v uname
uname
