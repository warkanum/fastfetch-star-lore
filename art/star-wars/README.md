# Star Wars

Three original Star Wars-inspired pixel sprites and colored ASCII drawings:
lightsaber, X-wing, and TIE fighter. Both rendering modes include brief film quotes.

| Subject | Sprite index | ASCII index | Quote |
| --- | --- | --- | --- |
| Lightsaber | 1 | 0 | “May the Force be with you.” |
| X-wing | 2 | 1 | “Stay on target.” |
| TIE fighter | 3 | 2 | “I have you now.” |

Run `fastfetch-star-lore star-wars`. Kitty uses the PNG sprites; other terminals
use ASCII with ANSI colors. Pin a sprite using `STAR_WARS_SPRITE_INDEX=1..3`
or a drawing using `STAR_WARS_ART_INDEX=0..2`. Set `STAR_LORE_RENDERER=raw`
to use ASCII in Kitty too.

The quotes are brief references from *A New Hope*, paired thematically with
the artwork. “Stay on target” is Gold Five’s line, not an X-wing pilot’s line;
“I have you now” is Darth Vader’s line, paired here with a standard TIE fighter.
See the official [quote collection](https://www.starwars.com/news/15-star-wars-quotes-to-use-in-everyday-life)
and [history of May the 4th](https://www.starwars.com/news/the-history-of-may-the-4th).

See [GENERATION.md](GENERATION.md) for the exact image prompts and tool provenance.
