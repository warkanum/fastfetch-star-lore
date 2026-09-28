# Fastfetch Star Lore

Colorful, lore-inspired artwork for [Fastfetch](https://github.com/fastfetch-cli/fastfetch). Stargate, Star Trek, Star Wars, and Independence Day use native full-color pixel sprites in Kitty and fall back to portable ANSI art elsewhere.

## Stargate gallery

These are the actual full-color Kitty sprite assets included in the package.

<p align="center">
  <img src="art/stargate/images/active-stargate.png" alt="Active Stargate" width="31%" />
  <img src="art/stargate/images/atlantis-city.png" alt="Atlantis City" width="31%" />
  <img src="art/stargate/images/puddle-jumper.png" alt="Puddle Jumper" width="31%" />
</p>

## Star Trek gallery

These are representative native Kitty sprite assets; the rotation includes more.

<p align="center">
  <img src="art/star-trek/images/federation-starship.png" alt="Federation-inspired starship" width="31%" />
  <img src="art/star-trek/images/klingon-bird-of-prey.png" alt="Klingon-inspired bird-of-prey" width="31%" />
  <img src="art/star-trek/images/transporter.png" alt="Transporter platform" width="31%" />
</p>

All full-color pixel sprites are original AI-generated artwork, created with OpenAI image generation and included as repository assets. They are lore-inspired designs, not converted show screenshots, promotional images, or copied artwork.

## Independence Day gallery

<p align="center">
  <img src="art/independence-day/images/mothership.png" alt="Original alien-invasion mothership" width="31%" />
  <img src="art/independence-day/images/interceptor.png" alt="Original alien interceptor" width="31%" />
  <img src="art/independence-day/images/alien-ambassador.png" alt="Original extraterrestrial ambassador" width="31%" />
</p>
<p align="center">
  <img src="art/independence-day/images/city-beam.png" alt="Original alien city beam" width="31%" />
  <img src="art/independence-day/images/resistance-interceptor.png" alt="Original resistance interceptor" width="31%" />
  <img src="art/independence-day/images/signal-beacon.png" alt="Original alien signal beacon" width="31%" />
</p>

## Star Wars gallery

<p align="center">
  <img src="art/star-wars/images/lightsaber.png" alt="Blue lightsaber" width="31%" />
  <img src="art/star-wars/images/x-wing.png" alt="X-wing starfighter" width="31%" />
  <img src="art/star-wars/images/tie-fighter.png" alt="TIE fighter" width="31%" />
</p>

## Franchises

| Category | Status | Contents |
| --- | --- | --- |
| `stargate` | Available | Full-color Kitty sprites: active Stargate, DHD, ZPM, Goa'uld hand device, staff weapon, Ancient chair, MALP, Atlantis City, Atlantis Gate, Puddle Jumper, Universe Gate, Destiny, Al'kesh, Ha’tak, Asgard cruiser, and Replicator; each with a brief terminal quote or caption |
| `star-trek` | Available | ANSI art: communicator, tricorder, phaser, warp core, Borg cube, PADD, and bat'leth. Kitty sprites: Federation-inspired starship, Klingon-inspired bird-of-prey, Vulcan science vessel, tricorder, transporter, and Vulcan salute; each with a brief terminal quote |
| `independence-day` | Available | Full-color Kitty sprites: city-scale mothership, alien interceptor, extraterrestrial ambassador, city beam, resistance interceptor, and signal beacon; each with a brief terminal quote. ANSI art includes brief movie-quote references |
| `star-wars` | Available | Full-color Kitty sprites and colored ASCII art: lightsaber, X-wing, and TIE fighter; each with a brief film quote |

## Install

Fastfetch and Zsh are required. Clone the repository, then install it:

```sh
git clone git@github.com:warkanum/fastfetch-star-lore.git
cd fastfetch-star-lore
./install.sh --renderer sprite
```

This installs the command into `~/.local/bin` and its art into `~/.local/share/fastfetch-star-lore`. Ensure `~/.local/bin` is on your `PATH`.

Choose `sprite` (the default) for full-color native Kitty images, or `raw` for portable plain ANSI art. To also start it automatically in new Zsh terminals:

```sh
./install.sh --shell --renderer raw
```

The renderer choice is stored in `~/.config/fastfetch-star-lore/config`; rerun the installer with the other choice to switch later. The installer adds a clearly marked block to `~/.zshrc` and will not add it twice.

## Update an existing install

From your repository checkout, copy the current artwork, sprite selectors, and
command into your existing installation:

```sh
./install.sh --update
```

This includes newly generated local assets. It preserves your existing settings
and leaves `~/.zshrc` alone unless you also pass `--shell`. To download published
changes first, run `git pull --ff-only` in the checkout, then run the update.

To change the renderer while updating, use
`./install.sh --update --renderer sprite` (or `raw`). If no settings file exists,
the update creates one using the default `sprite` renderer. The update requires
an existing installation and uses the same `XDG_DATA_HOME` and `XDG_CONFIG_HOME`
locations as installation; keep those values consistent if you customized them.

## Kitty sprites

Run the command inside [Kitty](https://sw.kovidgoyal.net/kitty/) with the `sprite` renderer to display the native full-color images. Kitty normally sets `TERM` to `xterm-kitty`; confirm it with:

```sh
echo "$TERM"
```

Do not set `TERM=xterm-kitty` manually in another terminal emulator: Fastfetch needs a real Kitty graphics-protocol terminal to display the sprites. If `TERM` is `xterm-kitty` and the installed renderer is `sprite`, the command automatically chooses the Kitty sprite path.

Verify the setup with a pinned sprite:

```sh
STARGATE_SPRITE_INDEX=1 fastfetch-star-lore stargate
```

Each Kitty sprite is followed by a short matching quote or caption as normal terminal text. Set `STAR_LORE_RENDERER=raw` to use portable ANSI art even in Kitty.

## Use

Run a category manually:

```sh
fastfetch-star-lore stargate
```

Independence Day lore is also available directly:

```sh
fastfetch-star-lore independence-day
```

Randomly choose from every available category:

```sh
fastfetch-star-lore random
```

`all` is an alias for `random`. This chooses a franchise first, then its normal artwork rotation chooses a sprite (or ANSI design).

By default Fastfetch uses its normal configuration. To use a specific Fastfetch configuration:

```sh
fastfetch-star-lore stargate --config ~/.config/fastfetch/config-pokemon.jsonc
```

In Kitty, Stargate uses native full-color pixel-art sprites and changes on each invocation. Pin one with `STARGATE_SPRITE_INDEX` from `1` through `16` (the active Stargate is `1`):

```sh
STARGATE_SPRITE_INDEX=2 fastfetch-star-lore stargate
```

In another terminal emulator, it falls back to ANSI art. Set `STAR_LORE_RENDERER=raw` to use that fallback in Kitty too.

In Kitty, Star Trek randomly selects a full-color sprite. Pin one with `STAR_TREK_SPRITE_INDEX` from `1` through `6` (the Federation-inspired starship is `1`):

```sh
STAR_TREK_SPRITE_INDEX=3 fastfetch-star-lore star-trek
```

Outside Kitty, Star Trek uses its ANSI-art rotation, which can be pinned with `STAR_TREK_ART_INDEX`.

Pin an Independence Day Kitty sprite with `INDEPENDENCE_DAY_SPRITE_INDEX` from `1` through `6`; its ANSI fallback can be pinned with `INDEPENDENCE_DAY_ART_INDEX` from `0` through `2`.

Star Wars includes three sprites and three matching ASCII drawings with quotes:

```sh
fastfetch-star-lore star-wars
STAR_WARS_SPRITE_INDEX=1 fastfetch-star-lore star-wars
STAR_LORE_RENDERER=raw STAR_WARS_ART_INDEX=0 fastfetch-star-lore star-wars
```

Sprite indices `1..3` select the lightsaber, X-wing, and TIE fighter respectively.
ASCII indices `0..2` select the same subjects. Star Wars also participates in
`random` and `all`. After updating a checkout, run `./install.sh --update` to
copy the new assets and command into an existing installation.

## Add a franchise

Put its renderer at `art/<category>/art.zsh`, add the category to `bin/fastfetch-star-lore`, and document it in the table above. ANSI renderers write to standard output; Kitty sprite categories can instead select an image asset for Fastfetch's native Kitty logo mode.

## License

[MIT](LICENSE)
