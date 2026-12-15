# find -prune with -delete: -delete turns on -depth, under which -prune does not stop the descent, so findutils
# refuses the command line before touching anything (status 1) unless -depth is given explicitly. Ours ignored
# the prune and deleted inside the pruned tree (blind run: project/.git emptied). Also: -delete is an action, so
# no default -print of the deleted names
mkdir -p project/.vcs/sub project/src
touch project/a.tmp project/src/b.tmp project/.vcs/c.tmp project/.vcs/sub/d.tmp project/keep.txt
find project -path project/.vcs -prune -o -type f -name '*.tmp' -print -delete 2>/dev/null; echo "prune+delete: $?"
find project | sort | tr '\n' ' '; echo
find project -name '*.tmp' -delete -o -prune 2>/dev/null; echo "delete then prune: $?"
find project -name zz -prune -o -print -delete -false 2>&1 | grep -c '^find: .*-prune'; echo "status: ${PIPESTATUS[0]}"
find project | sort | tr '\n' ' '; echo
# the safe spelling: prune by not descending, then delete what is left outside
find project -path project/.vcs -prune -o -type f -name '*.tmp' -print | sort
find project -name '*.tmp' -not -path 'project/.vcs/*' -delete; echo "no prune: $?"
find project | sort | tr '\n' ' '; echo
# -delete prints nothing by itself
mkdir -p gone/x; touch gone/x/f.tmp gone/y.tmp
find gone -name '*.tmp' -delete; echo "quiet delete: $?"
find gone | sort | tr '\n' ' '; echo
# an explicit -depth carries on as findutils does: -prune is then true and stops nothing
find gone -depth -prune -o -delete; echo "explicit depth: $?"
find gone -d -prune -o -name zz -delete; echo "explicit -d: $?"
find gone | sort | tr '\n' ' '; echo
