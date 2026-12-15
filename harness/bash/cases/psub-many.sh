# SPDX-License-Identifier: MIT
# Keep all input streams distinct when files occupy the low end of the preferred range.
for i in {1..6}; do exec {fd}>>audit; done
cmd=cat
for i in {1..50}; do cmd+=" <(echo $i)"; done
eval "$cmd" >merged
cat merged
