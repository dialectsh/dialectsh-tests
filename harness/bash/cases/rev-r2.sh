set -e; x=$(false; echo sub); echo "x=$x"
shopt -s inherit_errexit; y=$(false; echo sub2) || echo "y failed [$y]"; echo end
