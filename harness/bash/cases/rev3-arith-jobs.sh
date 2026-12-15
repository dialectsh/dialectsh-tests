# octal values in variables, arithmetic command errors, jobs/wait/kill/disown
x=010; echo $((x)) $((x+1)); declare -i d; d=010; echo $d
i=09; ((i>1)); echo "st=$?"; let 1/0; echo "let=$?"; for ((k=0;k<1/0;k++)); do :; done; echo "for=$?"
f() { ((1/0)); echo "in f $?"; }; f
kill -l TERM; kill -l 15 143 sigint RTMIN+2; kill -l abc; echo "kl=$?"; kill -9; echo "k9=$?"
sleep 1 & sleep 2 & jobs; jobs -p | wc -l; x=$(jobs -p); echo "x=$(echo $x | wc -w)"; (jobs); jobs %5; echo "j5=$?"
kill %1 %2; wait %1 %2
sleep .1 & wait $!; sleep 5 & kill %1; wait %1; echo "w=$?"
(exit 3) & (sleep .3; exit 4) & wait -n; echo "n1=$?"; wait -n -p v; echo "n2=$? $((v == $!))"
wait 12345; echo "stray=$?"
sleep 1 & disown; jobs; disown; echo "disown=$?"
h() { local y=1; declare -g y=6; echo "in h y=$y"; }; h; echo "top y=$y"
