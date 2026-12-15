# [no-cd]: the lines run where just was invoked; expressions (backticks, absolute_path) still from the justfile's directory
[no-cd]
run:
    @echo {{`cat value`}} {{file_name(absolute_path("value"))}} {{file_name(parent_directory(absolute_path("value")))}}
    @cat value
