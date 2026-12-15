# argument errors of builtins; posix mode: which errors end the shell
d=${TMPDIR:-/tmp}/dsh-case-bargs.$$; mkdir -p $d/pd; cd $d
run() { printf '%s\necho next $?\n' "$2" | "$BASH" $1 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "rc=$?"; }
for m in "" --posix; do
  echo "== mode $m"
  for t in 'for i in 1; do break abc; echo n; done' 'for i in 1; do break 1 2; echo n; done' 'f(){ return 1 2; echo n; }; f' \
    'f(){ return x 2; echo n; }; f' 'exit x 2' 'exit 1 2' 'shift x 2' 'shift 1 2' 'for i in 1 2; do break 0; echo n; done; echo $?' \
    'for i in 1; do for j in 1; do continue 0; done; echo o; done; echo $?' 'break; echo $?' 'eval -Z' 'eval -- echo hi' 'times -Z' \
    'readonly -Z' 'readonly -f nofunc' 'unset -fv x' 'return -Z' 'f(){ return -- 3; }; f' \
    'echo "echo sourced \$1" > pd/s.sh; source -p pd s.sh a' 'source -p' 'source -p nodir s.sh' 'source -Z x' \
    'export -p -Z' 'readonly -p 1a' 'shift -- 1' 'readonly r=1; export r=2' 'readonly r=1; unset r' 'readonly r=1; readonly r=2' \
    'set -Z' 'unset -Z x' 'trap -Z' 'set +o bogus' 'f(){ readonly 1a; echo inf; }; f' 'export 1a=2 b=3; echo $b' '. ./nofile' \
    'readonly r=1; r=2' 'readonly r=1; r=2 true' 'readonly r=1; r=2 :' 'echo 1 $((1/0))' ': $((1+))' 'echo ${#u?}' 'trap x BOGUS' \
    'set -- a; echo "[${!#}]"' 'HOME=/etc; a="~/x"; echo "<${a#~}> <${a/~}> <${a#\~}> <${a/x/~}>"' \
    'f(){ g; echo inf; }; g(){ return 1 2; echo ing; }; f'; do echo "-- $t"; run "$m" "$t"; done
done 2>&1 | grep -v '^declare'
# a quoted - ^ ! in a bracket expression is literal
: > 'ab[x'; : > a-q; : > azq; : > 'a^q'; : > 'a!q'
echo a[a\-z]*; echo a[\-]*; echo a[\^]*; echo a[\!]*; echo a["!"z]*
case b in [a\-c]) echo in;; *) echo out;; esac; case "^" in [\^x]) echo car;; esac
cd /; rm -rf $d
