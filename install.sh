#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [--update] [--shell] [--renderer sprite|raw]\n' "${0##*/}"
  printf '  --update  Refresh an existing installation from this checkout, preserving settings.\n'
}

install_shell=false
update=false
renderer=sprite
renderer_set=false
while [[ $# -gt 0 ]]; do
  case $1 in
    --shell) install_shell=true ;;
    --update) update=true ;;
    --renderer)
      [[ $# -ge 2 ]] || { printf '%s requires sprite or raw\n' "$1" >&2; exit 2; }
      renderer=$2
      renderer_set=true
      shift
      ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

case $renderer in
  sprite|raw) ;;
  *) printf 'Renderer must be sprite or raw\n' >&2; exit 2 ;;
esac

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
prefix="${XDG_DATA_HOME:-"$HOME/.local/share"}/fastfetch-star-lore"
bin_dir="$HOME/.local/bin"
config_dir="${XDG_CONFIG_HOME:-"$HOME/.config"}/fastfetch-star-lore"

if "$update" && [[ ! -f "$prefix/bin/fastfetch-star-lore" ]]; then
  printf 'No existing installation found at %s. Run ./install.sh first.\n' "$prefix" >&2
  exit 1
fi

# The source must remain available while the installed artwork is replaced.
if [[ -d "$prefix" && "$repo_dir" -ef "$prefix" ]]; then
  printf 'Run the installer from a separate repository checkout.\n' >&2
  exit 1
fi

write_settings=true
if "$update" && ! "$renderer_set" && [[ -f "$config_dir/config" ]]; then
  write_settings=false
fi

mkdir -p "$prefix" "$prefix/bin" "$bin_dir" "$config_dir"
rm -rf "$prefix/art"
cp -R "$repo_dir/art" "$prefix/art"
install -m 755 "$repo_dir/bin/fastfetch-star-lore" "$prefix/bin/fastfetch-star-lore"
ln -sfn "$prefix/bin/fastfetch-star-lore" "$bin_dir/fastfetch-star-lore"
if "$write_settings"; then
  printf 'renderer=%s\n' "$renderer" > "$config_dir/config"
fi

if "$install_shell"; then
  zshrc="$HOME/.zshrc"
  marker='# fastfetch-star-lore'
  touch "$zshrc"
  if ! grep -Fqx "$marker" "$zshrc"; then
    cat >> "$zshrc" <<'EOF'

# fastfetch-star-lore
fastfetch-star-lore all --config "$HOME/.config/fastfetch/config-pokemon.jsonc"
EOF
  fi
fi

if "$update"; then
  printf 'Updated Fastfetch Star Lore artwork and command from %s.\n' "$repo_dir"
  if ! "$write_settings"; then
    printf 'Existing settings preserved.\n'
  fi
else
  printf 'Installed Fastfetch Star Lore with the %s renderer. Run: fastfetch-star-lore stargate\n' "$renderer"
fi
