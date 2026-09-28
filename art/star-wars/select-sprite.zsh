#!/usr/bin/env zsh
# Prints a randomly selected native Kitty image for the Star Wars category.

local script_dir=${0:A:h}
local -a sprites=(lightsaber.png x-wing.png tie-fighter.png)
local index=${STAR_WARS_SPRITE_INDEX:-$((RANDOM % 3 + 1))}
case $index in
  1|2|3) ;;
  *) print -u2 'STAR_WARS_SPRITE_INDEX must be between 1 and 3'; exit 2 ;;
esac
print -r -- "$script_dir/images/${sprites[index]}"
