# cd: only what the argument names is looked at before a .. (not what $PWD gave): out of a removed directory;
# -P from there relative to it; an inherited OLDPWD kept only when it names a directory
d=$(mktemp -d); cd "$d"; mkdir -p cdt/a
for t in 'cd cdt; mkdir gone; cd gone; rmdir ../gone; cd ..; echo "st=$? ${PWD#$D}"' 'cd cdt; cd nonexist/../a; echo "st=$? ${PWD#$D}"' 'cd cdt; mkdir g2; cd g2; rmdir ../g2; cd ../a; echo "st=$? ${PWD#$D}"' 'cd cdt; mkdir g3; cd g3; rmdir ../g3; cd ./..; echo "st=$? ${PWD#$D}"' 'cd cdt; mkdir g4; cd g4; rmdir ../g4; cd "$PWD/.."; echo "st=$? ${PWD#$D}"' 'cd cdt; touch file; cd file/../a; echo "st=$? ${PWD#$D}"; rm file' 'cd cdt; mkdir g5; cd g5; rmdir ../g5; cd -P ..; echo "st=$? ${PWD#$D}"' 'cd cdt; cd a/../nonexist/..; echo "st=$? ${PWD#$D}"' 'cd cdt/a; cd ../../cdt/a/..; echo "st=$? ${PWD#$D}"'; do
  D=$d "$BASH" -c "$t" 2>/dev/null; done
for o in /nonexistent/path / "" rel; do env OLDPWD="$o" "$BASH" -c 'declare -p OLDPWD; echo "${OLDPWD-unset}"; env | grep ^OLDPWD= || echo noenv'; done
# The working directory still exists under a new name.
mkdir staging
(cd staging && /usr/bin/mv ../staging ../release && mkdir assets && cd assets && echo "${PWD##*/release/}")
cd /; rm -r "$d"
