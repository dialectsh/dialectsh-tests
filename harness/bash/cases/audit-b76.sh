# env tells why a command will not run (126),
# searches the PATH the shell exports, gives the command $_ as bash gave env, refuses bad -u names and tells write
# errors; a child bash checks an inherited PWD as written; pushd -n, popd's operand check, DIRSTACK=([-1]=x)
"$BASH" -c 'mkdir -p nx; echo '"'"'echo hi'"'"' > nx/scr; env -i PATH=nx scr; echo $?; env PATH=nx scr; echo $?; env PATH=/usr bin; echo $?; env /usr/bin/env/notdir; echo $?; env nx; echo $?; env ./nx/nope; echo $?; rm -rf nx
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(unset PATH; command -p env no_such_cmd_x; echo $? ${PATH-unset}); (PATH=/usr/sbin:/usr/bin; export -n PATH; env sysctl -n kernel.ostype; echo $?)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'env -u _ /usr/bin/printenv _; echo $?; env _=marker /usr/bin/printenv _; env -u UNUSED /usr/bin/printenv _; env -u FOO=old true; echo $?; env -i Z=1 A=2 Z=3; env >&-; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /usr; for p in /bin/.. /nonexist/../usr /usr//; do PWD=$p bash -c '"'"'printf "%s\n" "$PWD"; pwd -L'"'"'; done; cd /usr/bin; PWD=/bin// bash -c '"'"'printf "%s\n" "$PWD"; pwd -L'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; pushd -n; echo $?; popd nonsense; echo $?; (unset PWD OLDPWD; set -a; cd /usr && declare -p OLDPWD); pushd -n /usr >/dev/null; DIRSTACK=([1]=/tmp); dirs; DIRSTACK=([-1]=/x); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
