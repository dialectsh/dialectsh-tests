# SPDX-License-Identifier: MIT
#> deploy
APP_ENV = dev
export APP_ENV
undefine APP_ENV
deploy: APP_ENV = production
deploy: show
show: ; @echo "recipe=$${APP_ENV-unset} shell=$(shell echo $${APP_ENV-unset}) make=$(APP_ENV)"
