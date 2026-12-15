export FOO := "bar"
export EMPTY := ""
plain := "p"
use:
    echo "FOO=$FOO EMPTY=${EMPTY-unset} plain=${plain-unset}"
bt := `echo backtick-$FOO`
b:
    echo {{bt}}
