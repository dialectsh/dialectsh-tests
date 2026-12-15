export NULVAR := "a\u{0}b"
plain := "p"
a: b (c `exit 3`)
b:
    echo B
c x:
    echo {{x}}
nul-line:
    echo a{{"\u{0}"}}b
nul-bt:
    echo {{ `printf x` }}
nul-env:
    echo "$NULVAR"
nul-script:
    #!/bin/sh
    echo {{"\u{0}"}}
deps-ok: b (c "1") (c `echo 2`)
    echo done
