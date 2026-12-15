# the EXIT trap runs where exit is called: active functions' locals are visible
bash -c 'f() { local -r v=inner; trap "echo trap v=\$v w=\$w FN=\${FUNCNAME[*]}" EXIT; g; echo no; }; g() { local w=gw; exit 3; }; v=global; f'; echo "rc=$?"
bash -c 'trap "echo trap st=\$?; exit 7" EXIT; f() { exit 4; }; f'; echo "rc=$?"
# (the caller's report of a child killed by a signal is not printed by ours: run it where the report is dropped)
( bash -c 'f() { local v=inner; trap "echo sig v=\$v st=\$?" EXIT; kill -TERM $$; echo after; }; v=global; f'; echo "rc=$?" ) 2>/dev/null
kill -TERM xyz 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; kill %9 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
