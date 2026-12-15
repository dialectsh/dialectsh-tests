# basics: variables, interpolation, params, deps, sigils, continuation, conditionals, functions, constants
set shell := ["bash", "-c"]
greeting := "hello"
name := 'world' + "!"
path := "a" / "b" / ("c" + "d")
abs := / "root"
cond := if greeting == "hello" { "yes" } else if name != "x" { "maybe" } else { "no" }
esc := "tab\there\nnl \"q\" back\\slash \u{1F600}"
_private := "hidden"
quoted := quote("it's")
joined := join("a", "b", "/abs", "c")
repl := replace("aXbXc", "X", "--")
envd := env_var_or_default("JUST_TEST_UNSET_VAR", "dflt")
envh := env("JUST_TEST_SET_VAR", "fallback")
hex := HEX + PATH_SEP

# say hello
default: greet

# greet someone
greet who=name:
    echo {{greeting}}, {{who}}
    @echo quiet line
    -false
    @-echo both sigils
    echo {{{{not interpolated}}
    echo continued \
        line \
      here
    echo {{ if who == "bob" { "hi bob" } else { "not bob" } }}

args a b="B" +rest="r1":
    echo a={{a}} b={{b}} rest={{rest}}

star *xs:
    echo "[{{xs}}]"

dep-args x: (args x "two") (args "1" "2" "3" "4")
    echo dep-args {{x}}

after: && greet args2
    echo before-subsequents

args2: (args "s")
    echo args2

fail:
    echo before
    exit 7
    echo never

fail-shebang:
    #!/usr/bin/env bash
    echo in script
    exit 5

shebang a="1":
    #!/usr/bin/env bash
    set -eu
    echo "shebang {{a}} line $LINENO"
    printf '%s\n' "{{esc}}"

py:
    #!/usr/bin/env python3
    print("python", 6 * 7)

paths:
    echo {{justfile_directory()}} {{justfile()}} {{invocation_directory()}}
    echo {{justfile_dir()}}
    pwd

funcs:
    echo {{quoted}} {{joined}} {{repl}} {{envd}} {{envh}} {{hex}} {{path}} {{abs}} {{cond}}

colors:
    echo {{RED}}red{{NORMAL}}

empty-lines:
    echo one

    echo two


@quiet-recipe:
    echo shown-by-default-not
    @echo echoed-because-inverted

comments:
    # a comment line is passed to the shell and echoed
    echo after-comment
