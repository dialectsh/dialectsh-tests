set export
set positional-arguments
set ignore-comments
set dotenv-load := false
set windows-shell := ["cmd.exe", "/c"]
exported := "EXP"
empty := ""

show-env $param="P" other="O":
    # ignored comment
    echo "exported=$exported param=$param other=$other empty=${empty-unset}"
    echo "positional: $0 $1 $2 $#"

script x="1" y="2":
    #!/usr/bin/env bash
    echo "script args: $# $1 $2 exported=$exported"
