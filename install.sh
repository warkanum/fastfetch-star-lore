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

add_path_to_zshrc() {
  local zshrc="$HOME/.zshrc" path_marker='# fastfetch-star-lore PATH'
  local line='export PATH="$HOME/.local/bin:$PATH"'
  touch "$zshrc"
  if ! grep -Fqx "$path_marker" "$zshrc"; then
    if grep -Fqx '# fastfetch-star-lore' "$zshrc"; then
      # PATH must be set before the fastfetch-star-lore call that follows the marker.
      local tmp
      tmp=$(mktemp)
      awk -v m="$path_marker" -v l="$line" '
        !done && $0 == "# fastfetch-star-lore" { print m; print l; print ""; done=1 }
        { print }' "$zshrc" > "$tmp"
      cat "$tmp" > "$zshrc"
      rm -f "$tmp"
    else
      printf '\n%s\n%s\n' "$path_marker" "$line" >> "$zshrc"
    fi
  fi
  printf 'Added %s to PATH in %s. Open a new shell or run: source %s\n' "$bin_dir" "$zshrc" "$zshrc"
}

path_configured() {
  case ":$PATH:" in *":$bin_dir:"*) return 0 ;; esac
  [[ -f "$HOME/.zshrc" ]] || return 1
  # An uncommented line mentioning ~/.local/bin, or our own marker.
  grep -Eq '^[[:space:]]*[^#[:space:]].*\.local/bin' "$HOME/.zshrc" ||
    grep -Fqx '# fastfetch-star-lore PATH' "$HOME/.zshrc"
}

if path_configured; then
  :
else
  printf '\nNote: %s is not on your PATH, so "fastfetch-star-lore" will not be found.\n' "$bin_dir"
  if "$install_shell"; then
    add_path_to_zshrc
  elif [[ -t 0 ]]; then
    read -r -p "Add it to PATH in ~/.zshrc now? [y/N] " answer || answer=
    case $answer in
      [yY]|[yY][eE][sS]) add_path_to_zshrc ;;
      *) printf 'Skipped. Add manually: export PATH="$HOME/.local/bin:$PATH"\n' ;;
    esac
  else
    printf 'Add it with: export PATH="$HOME/.local/bin:$PATH"\n'
  fi
fi
