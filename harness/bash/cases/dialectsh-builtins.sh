# Expected dialectsh-specific help, refusals and dispatch counters.
if [[ -n ${DIALECTSH_VERSION-} ]]; then
  page=$(help history enable bind suspend read)
  [[ $page == *'history -a|-r|-w [filename] or history -s arg'* ]] || exit 1
  [[ $page != *'-f filename'* && $page != *'-x keyseq'* ]] || exit 2
  [[ $page == *'suspend (unsupported)'* && $page == *'settings ignored'* ]] || exit 3
  [[ $page == *'-e  Ignored.'* && $page == *'-E  Ignored.'* && $page == *'-i  Accept initial text but ignore it.'* ]] || exit 4
  [[ $(help -s read) == 'read: read [-rs]'* && $(help -s bind) == *'settings ignored'* ]] || exit 11
  for name in history enable suspend read; do
    synopsis=$(help -s "$name")
    diagnostic=$("$name" -Q 2>&1)
    [[ $diagnostic == *"$name: usage: ${synopsis#*: }" ]] || exit 10
  done
  history -p hello 2>/dev/null && exit 5
  history -n hist 2>/dev/null && exit 6
  enable -f mod sample 2>/dev/null && exit 7
  stats=$(DSH_STATS=1 "$BASH" -c 'sleep 0.01 & wait "$!"' 2>&1)
  [[ $stats == '[stats] children=1 strands=0 applets=0' ]] || exit 8
  stats=$(DSH_STATS=1 "$BASH" -c '{ sleep 0.01; } & wait "$!"' 2>&1)
  [[ $stats == '[stats] children=0 strands=1 applets=0' ]] || exit 9
fi
