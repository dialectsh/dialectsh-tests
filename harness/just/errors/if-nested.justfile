a := "1"
b := if a == "1" { if a != "2" { "in" } else { "x" } } else { "out" }
r:
    echo {{b}}
