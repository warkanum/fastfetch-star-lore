# Shared brief film quotes for sprite and ASCII renderers.
star_wars_quote() {
  case $1 in
    lightsaber) print -r -- '"May the Force be with you."' ;;
    x-wing) print -r -- '"Stay on target."' ;;
    tie-fighter) print -r -- '"I have you now."' ;;
    *) return 2 ;;
  esac
}
