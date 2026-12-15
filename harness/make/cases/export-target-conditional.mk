# SPDX-License-Identifier: MIT
#> deploy
export APP_ENV
$(info global=$(origin APP_ENV)/[$(APP_ENV)])
deploy: APP_ENV ?= production
deploy: show
show: ; @echo "deploying $${APP_ENV:-staging} make=[$(APP_ENV)] env=[$${APP_ENV-unset}]"
