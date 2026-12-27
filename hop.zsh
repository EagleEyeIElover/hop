# Source from ~/.zshrc to animate git and build commands automatically.
HOP_BIN="$HOME/Applications/Hop.app/Contents/MacOS/Hop"

# hop-run <kind> <command...>   e.g. hop-run task sleep 5
hop-run() {
  local kind=$1; shift
  [[ -n $CLAUDECODE ]] && { "$@"; return }   # Hop spots agent commands by itself
  local id="$$-$RANDOM" result=fail
  "$HOP_BIN" start $kind $id 2>/dev/null
  {
    "$@" && result=done
  } always {
    # runs even after Ctrl-C
    local code=$?
    "$HOP_BIN" $result $kind $id 2>/dev/null
  }
}

git() {
  [[ -n $CLAUDECODE ]] && { command git "$@"; return }   # agent pushes use a hook
  local -a rest=("$@")
  # skip global options to find the subcommand
  while [[ ${rest[1]} == -* ]]; do
    [[ ${rest[1]} == (-C|-c) ]] && shift 1 rest
    shift 1 rest
  done
  case ${rest[1]} in
    push|pull|merge|commit|clone)
      if (( ${rest[(I)--dry-run|--help|-h|--abort]} )); then command git "$@"
      else hop-run ${rest[1]} command git "$@"; fi ;;
    *) command git "$@" ;;
  esac
}

hop-pkg() {
  local tool=$1; shift
  local a="$1"; [[ $a == run ]] && a="$2"
  case $a in
    build*) hop-run build command $tool "$@" ;;
    test*)  hop-run test command $tool "$@" ;;
    install|i|add|ci) hop-run install command $tool "$@" ;;
    *) command $tool "$@" ;;
  esac
}
npm()   { hop-pkg npm "$@" }
pnpm()  { hop-pkg pnpm "$@" }
yarn()  { hop-pkg yarn "$@" }
bun()   { hop-pkg bun "$@" }
cargo() { hop-pkg cargo "$@" }
swift() { hop-pkg swift "$@" }
make()  { hop-run build command make "$@" }
