# an autoloaded function with no file
autoload -Uz nosuchfn; nosuchfn a; print st=$?
fpath=(); autoload -U other; other; print st=$?
