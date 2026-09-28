#!/usr/bin/env zsh
# Original ASCII drawings with ANSI color and brief film quotes.

local script_dir=${0:A:h}
source "$script_dir/quotes.zsh"
local reset=$'\033[0m' blue=$'\033[38;5;39m'
local silver=$'\033[38;5;250m' red=$'\033[38;5;203m'
local gold=$'\033[38;5;220m'
local subject

# Set STAR_WARS_ART_INDEX=0..2 to pin a drawing.
case ${STAR_WARS_ART_INDEX:-$((RANDOM % 3))} in
  0)
    subject=lightsaber
    printf '%s' "$blue"
    cat <<'ART'
             /\
             ||
             ||
             ||
             ||
             ||
ART
    printf '%s' "$silver"
    cat <<'ART'
            [==]
            |o=|
            |##|
            [__]
         LIGHTSABER
ART
    ;;
  1)
    subject=x-wing
    printf '%s' "$red"
    cat <<'ART'
  \==\                 /==/
   \==\       ^       /==/
    \==\     /_\     /==/
     \==\___/ | \___/==/
      [O]===|o|===[O]
     /==/---\ | /---\==\
    /==/     \_/     \==\
   /==/       V       \==\
  /==/                 \==\

           X-WING
ART
    ;;
  2)
    subject=tie-fighter
    printf '%s' "$silver"
    cat <<'ART'
    /||\           /||\
   /||||\         /||||\
  | |||| | .---. | |||| |
  | |||| |=|/|\|=| |||| |
  | |||| |=|-O-|=| |||| |
  | |||| |=|\|/|=| |||| |
  | |||| | '---' | |||| |
   \||||/         \||||/
    \||/           \||/

         TIE FIGHTER
ART
    ;;
  *) print -u2 'STAR_WARS_ART_INDEX must be between 0 and 2'; exit 2 ;;
esac
printf '%s\n' "$reset"
printf '%s%s%s\n' "$gold" "$(star_wars_quote "$subject")" "$reset"
