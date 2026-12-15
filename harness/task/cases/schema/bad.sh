#!/bin/sh
# SPDX-License-Identifier: MIT
# The differential harness compares status and stdout, and catches any marker
# left by a dynamic variable before the schema error.
echo "version: '3'" >Taskfile.yml
case $1 in
  root)
    echo "$2" >>Taskfile.yml
    case $2 in tasks:*) ;; *) echo 'tasks: {default: echo ran}' >>Taskfile.yml;; esac ;;
  task|include)
    echo 'vars: {CHECK: {sh: "echo ran > marker"}}' >>Taskfile.yml
    if [ "$1" = include ]; then
      echo 'includes: {lib: lib.yml}' >>Taskfile.yml
      echo 'tasks: {default: echo ran}' >>Taskfile.yml
      printf "version: '3'\ntasks: {unused: {%s}}\n" "$2" >lib.yml
    else
      printf 'tasks: {default: {%s}, sub: echo sub}\n' "$2" >>Taskfile.yml
    fi ;;
esac
$T
