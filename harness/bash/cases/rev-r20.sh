set -- -b; getopts b: o; echo "$o [${OPTARG-u}]"; OPTIND=1; OPTERR=0; set -- -x; getopts a o; echo "$o [${OPTARG-u}]"
OPTERR=1; OPTIND=1; getopts a o; echo "$o"
command -v echo ls nosuch; echo "cv=$?"; command -v nosuch; echo "cv=$?"
