# exported functions: only a text whose first command is the definition is imported
for v in '() { echo ok; }' $'() { :; }\n)' '() { :; }; echo INJECTED' $'() { :; }\ng() { echo other; }' 'x'; do
  env "BASH_FUNC_rm%%=$v" bash -c 'type -t rm; type -t g; echo st' 2>&1 | sed 's/^[^:]*: \(warning\|error\)/\1/'
done
