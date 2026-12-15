top := "root"
# show where we are
where:
    pwd
    echo {{justfile_directory()}} {{invocation_directory()}} {{top}}
other x="1":
    echo other {{x}}
