# functions: RETURN trap return, unset -f drops the export, local PATH/GLOBIGNORE restored, unset x[0] of
# a caller's local, function f ( list ), quoted names refused, imported functions' source; source restores the
# positional parameters after shift (set at the top level keeps them); a trap sees $? of wait or the command
T=$(mktemp -d) || exit 1; trap 'rm -rf "$T"' EXIT; cd "$T" || exit 1
"$BASH" -c 'f(){ . /dev/stdin inner <<< '"'"'shift'"'"'; printf '"'"'<%s>\n'"'"' "$1"; }; f outer
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'PATH=/usr/bin; f(){ local PATH=/bin; hash cat; }; f; hash -t cat 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'function f (echo ok); f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ echo "$BASH_SOURCE"; }; export -f f
bash -c '"'"'shopt -s extdebug; f; declare -F f'"'"' child
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ :; }; export -f f; unset -f f; f(){ :; }; declare -pF f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap '"'"'trap - RETURN; :; return'"'"' RETURN; false; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local GLOBIGNORE=x; }; f; shopt -p dotglob
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=outer; g(){ unset '"'"'x[0]'"'"'; }; f(){ local x=inner; g; echo "${x-unset}"; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ function '"'"'a b'"'"' { :; }; } 2>/dev/null; echo $?
{ foo\-bar(){ :; }; } 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ BODY; }; declare -f f | sed -n '"'"'3p'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for sig in HUP INT TERM USR1; do
  trap '"'"'echo "trap:$?"'"'"' "$sig"
  (sleep .06; kill -"$sig" $$) &
  sleep .18 &
  wait "$!" 2>/dev/null
  echo "wait=$?"
  wait 2>/dev/null
  trap - "$sig"
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for sig in HUP INT TERM USR1; do
  trap '"'"'echo "trap:$?"'"'"' "$sig"
  /bin/sh -c '"'"'kill -"$1" "$PPID"; echo child; exit 7'"'"' sh "$sig"
  echo "cmd=$?"
  trap - "$sig"
done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'shift; echo "in:$*"\n'"'"' > s1.sh; printf '"'"'set -- new; echo "in:$*"\n'"'"' > s2.sh
f(){ . ./s1.sh inner x; echo "<$*>"; . ./s2.sh a; echo "<$*>"; }; f outer o2; set -- top; . ./s1.sh a b; echo "[$*]"; . ./s2.sh a b; echo "[$*]"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'function f (echo ok); f; declare -f f; function '"'"'a b'"'"' { :; }; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
