# Demon's Crest: area map, item tracker and autosave (v8.4)

A patch for Demon's Crest (SNES, USA). It adds an in-game map of each area (SELECT), a list of what is
still to find, item descriptions on the pause screen, and an autosave.

**There is no game here.** You need your own ROM: USA, headerless, 2,097,152 bytes, CRC32 `E8236AD2`.

## AI disclosure

What this project adds was written with Claude, an AI model from Anthropic, under the maintainer's supervision.

## Install
Apply the patch in [`releases/v8.4`](releases/v8.4) to a clean ROM with Floating IPS, beat or ROM Patcher JS.
The result is 4 MB, CRC32 `77755386`. Details and version history: [README_v8.4.txt](releases/v8.4/README_v8.4.txt).

## Source
[`src/`](src) holds the 65816 code and tables, assembled with [Asar](https://github.com/RPGHacker/asar).
Some tables were generated from the game's level data, and the small `.bin` files are graphics the patch uses.

## Credits
What this project adds was built with Claude, from Anthropic, under the maintainer's supervision.
What this project adds is licensed under PolyForm Noncommercial 1.0.0; see [LICENSE](LICENSE).

Demon's Crest, its data, characters and name belong to Capcom. This is an unofficial fan project,
not connected with Capcom. Asar, Floating IPS and the emulators used for testing belong to their authors.
