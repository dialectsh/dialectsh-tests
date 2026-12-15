set shell := ["/bin/bash", "-eu", "-c"]
export PATH := "/no-such-directory"
check:
    @echo "$0"
