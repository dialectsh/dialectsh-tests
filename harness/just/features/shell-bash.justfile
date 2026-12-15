set shell := ["bash", "-c"]
arr:
  a=(1 2 3); echo "${#a[@]}"; echo ok
unb:
  echo $UNSETX; false
