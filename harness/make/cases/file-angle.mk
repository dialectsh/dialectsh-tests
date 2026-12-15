# SPDX-License-Identifier: MIT
#! echo unreleased >VERSION
#> show
#! echo angled >'>VERSION'
#> show
v := $(file <>VERSION)
show: ; @printf 'version=%s\n' '$(v)'; cat VERSION
