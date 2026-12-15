# sticky emulation: a function defined or marked for autoload under emulate MODE -c
# keeps that mode and its -o options when called later; the caller's options come back on return
x="a b"
emulate sh -c 'f() { for w in $x; do print "f<$w>"; done; }'
f
# (sourced under it, as zsh login files do with /etc/profile)
print 'g() { for w in $x; do print "g<$w>"; done; }' > sticky_lib.sh
emulate sh -c '. ./sticky_lib.sh'
g
rm -f sticky_lib.sh
# a sticky sh function calls a sticky zsh one and a plain one (which runs under the caller's options) and back
emulate zsh -c 'z() { for w in $x; do print "z<$w>"; done; }'
n() { for w in $x; do print "n<$w>"; done; }
emulate sh -c 'h() { z; n; for w in $x; do print "h<$w>"; done; }'
h
for w in $x; do print "top<$w>"; done
# -o options are kept with the mode
emulate zsh -o shwordsplit -c 'o() { for w in $x; do print "o<$w>"; done; }'
o
# a definition outside -c loses it
emulate sh -c 'k() { :; }'
k() { for w in $x; do print "k<$w>"; done; }
k
# emulate -L zsh inside a sticky function, and options set in one, end with it
emulate sh -c 'm() { emulate -L zsh; for w in $x; do print "m<$w>"; done; }'
m
emulate sh -c 'p() { setopt errexit; }'
p
[[ -o errexit || -o shwordsplit ]] || print restored
# a function marked for autoload under it is loaded and run under it
mkdir -p sticky_fn
print 'afn() { for w in $x; do print "a<$w>"; done; }' > sticky_fn/afn
fpath=($PWD/sticky_fn $fpath)
emulate sh -c 'autoload afn'
afn
afn
rm -rf sticky_fn
