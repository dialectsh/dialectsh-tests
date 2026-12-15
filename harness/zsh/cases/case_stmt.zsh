for v in apple Banana 42 ""; do
  case $v in
    a*) print a-word ;;
    [A-Z]*) print cap ;;
    [0-9]*) print number ;;
    '') print empty ;;
  esac
done
