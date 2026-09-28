# AI image generation instructions

These instructions describe the workflow and prompts used for the Ha’tak,
Asgard cruiser, and Replicator sprites generated on 2026-09-28. The exact
prompts for older images are not recorded here.

## Tool and output

- Use the built-in OpenAI `image_gen` tool, with one generation call per asset.
- The tool did not expose the exact model version for this batch.
- Generate original lore-inspired pixel artwork as PNG files with genuine
  transparency. Preserve the generated alpha channel when saving.
- Save project assets in `art/<category>/images/` using descriptive kebab-case
  filenames. Do not overwrite existing images unless replacement is requested.

## Workflow

1. Inspect an existing sprite to understand the collection’s visual style.
   For this batch, `art/stargate/images/puddle-jumper.png` was inspected.
   It informed the written style description; it was not passed to the
   generation tool as an image reference.
2. Choose the subject and describe its defining silhouette, materials, and
   lighting accents. Use the template below, replacing only the subject line
   when generating matching assets.
3. Generate each asset separately. Request actual transparency rather than a
   black background or a painted checkerboard.
4. Inspect the result for subject, composition, style, cropped edges, unwanted
   text, and background artifacts. Check that the PNG has an alpha channel
   with transparent pixels. If it needs correction, use the image tool for a
   targeted edit and recheck the result.
5. Copy the selected output into the project, preserving its alpha channel.
   The three images in this batch were saved without resizing or other edits.
6. To include an image in the terminal rotation, append its filename to
   `art/stargate/select-sprite.zsh`, add a matching caption in
   `bin/fastfetch-star-lore`, and update the README’s collection and index range.
   Keep existing indices stable. Original captions should not be presented as
   quotations from the series.
7. Validate the PNG files, sprite selection, shell syntax, and patch whitespace.
   Record the final prompts and tool used alongside the assets.

## Reusable prompt

```text
Use case: stylized-concept
Asset type: standalone full-color pixel-art sprite for a Kitty terminal artwork collection.
Subject: [Describe one lore-inspired subject, its shape, materials, and light accents.]
Style/medium: intricate retro science-fiction pixel art, crisp stepped pixel edges, metallic pixel-cluster shading, strong readable silhouette, restrained glowing highlights. Original illustration, not a screenshot.
Composition: one isolated subject centered, three-quarter isometric view, entire object visible, generous clear margin on all sides, portrait canvas.
Scene/backdrop: genuinely transparent background with alpha; no environment, no ground plane or shadow, no checkerboard drawn into the image.
Constraints: no text, logos, border, watermark, extra objects, or sprite sheet.
```

## Exact subject lines used

Combine each subject line below with the unchanged template above to reproduce
the complete prompt submitted for that asset. Generation results may vary.

### Ha’tak — `ha-tak.png`

```text
Subject: A Stargate-inspired Goa'uld Ha'tak mothership: imposing golden bronze central pyramid surrounded by a dark angular triangular spacecraft frame, tiny amber lights.
```

### Asgard cruiser — `asgard-cruiser.png`

```text
Subject: A Stargate-inspired Asgard cruiser: broad silver-gray alien vessel with a sculpted hammerhead bow, elongated central hull, twin rear engine structures, luminous blue engine accents.
```

### Replicator — `replicator.png`

```text
Subject: A Stargate-inspired Replicator: one small menacing mechanical beetle assembled from interlocking silver-gray rectangular metal blocks, six articulated angular legs, intricate segmented body.
```

The complete per-image prompts are also preserved in
[`art/stargate/GENERATION.md`](art/stargate/GENERATION.md).

The Star Wars lightsaber, X-wing, and TIE fighter use the same style and
transparency constraints, with subject-specific composition. Their complete
prompts are in [`art/star-wars/GENERATION.md`](art/star-wars/GENERATION.md).
