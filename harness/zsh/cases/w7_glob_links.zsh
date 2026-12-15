# W7-30: **/ does not go through symbolic links to directories, ***/ does; ** not before a slash is *
mkdir -p d/sub/deep e; touch d/sub/f d/sub/deep/f e/f d/f; ln -s sub d/link; ln -s ../e d/sub/el
print -rl -- d/**/f; print --
print -rl -- **/f; print --
print -rl -- d/***/f; print --
print -rl -- ***/f; print --
print -rl -- d/**/; print --
print -rl -- d/***/; print --
print -rl -- d/**/*(/); print --
print -rl -- d/**; print --
print -rl -- d/link/**/f
