set quiet
set shell := ["sh", "-cu"]
x := "1"
a:
    echo quiet-setting {{x}}
    @echo at-line
b:
    #!/bin/sh
    echo script
