x := if "abc" =~ "a.c" { "y" } else { "n" }
a:
    echo {{x}}
