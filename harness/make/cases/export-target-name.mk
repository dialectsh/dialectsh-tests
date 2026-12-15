# SPDX-License-Identifier: MIT
#> staging
#> disabled
#> pattern.x
export APP_ENV
staging: APP_ENV = staging
staging: deploy
disabled: unexport APP_ENV = disabled
disabled: deploy
%.x: APP_ENV = pattern
%.x: deploy
deploy: ; @echo "deploying $${APP_ENV:-production}"
