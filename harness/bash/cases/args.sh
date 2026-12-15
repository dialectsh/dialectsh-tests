tf() {
  local tags=() current_tags=()
  while (( $# > 0 )); do
    case "$1" in
      --description) local d=; eval "printf -v d '%s' \"$2\""; shift 2 ;;
      --tags) if [[ "$2" != "" ]]; then IFS=',' read -ra current_tags <<<"$2"; tags+=("${current_tags[@]}"); fi; shift 2 ;;
      --) shift; break ;;
      *) echo "unknown $1"; return 1 ;;
    esac
  done
  echo "d=$d rest=$* n=$#"
  local qp; printf -v qp " %q" "$@"; qp=${qp:1}; echo "qp=[$qp]"
}
tf --description simple --tags "" --tags "a,b" -- test_simple
tf --description 'with space' -- 'x y' z
