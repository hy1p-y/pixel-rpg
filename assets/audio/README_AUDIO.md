# Audio setup

This prototype uses CC0 audio and caches it automatically on first run under `user://audio_cache`.

## Music
- **Medieval: The Old Tower Inn** — RandomMind
- Source: https://opengameart.org/content/medieval-the-old-tower-inn
- License: CC0 1.0
- Runtime target volume: **-14 dB**, with a 2.2-second fade-in.

## Sound effects
- **80 CC0 RPG SFX** — rubberduck
- Source: https://opengameart.org/content/80-cc0-rpg-sfx
- License: CC0 1.0
- Mirror used for first-run cache: https://github.com/lavenderdotpet/CC0-Public-Domain-Sounds/tree/main/80-CC0-RPG-SFX

Used events in this build:
- Player attack: blade_01/02/03
- Enemy attack: blade_02/03
- Player hurt: creature_hurt_01
- Enemy hurt: creature_hurt_02
- Enemy death: creature_die_01
- Gold pickup: item_coins_01/02
- Gold deposit: item_coins_03/04

The audio manager randomizes closely related variants and applies a subtle 0.97–1.03 pitch variation to keep repeated effects from sounding identical.
