# PixelRPG Tiny Swords Test — v0.4

This build is intentionally editor-friendly. The demo world is no longer drawn procedurally; it uses real `TileMapLayer` nodes and the Tiny Swords tileset.

## Core test loop

1. Player starts near House3.
2. Walk to a Gold Resource and pick it up.
3. Player switches to Tiny Swords Pawn Gold idle/run animations.
4. While carrying, another gold cannot be picked up.
5. Return to House3; gold is deposited, the default Pawn animation returns, and delivered gold increases by one.

House3 is fixed at `(406, 1054)` in the demo map.

Enemies attack once every 1.5 seconds; animation and damage are synchronized. Tiny Swords particle animations are used for pickup/deposit and enemy death.

See `README_MAP_EDITING.md` for map editing and `scenes/library/README_LIBRARY.md` for drag-and-drop assets.

## v0.5 audio
- Background music: Medieval: The Old Tower Inn (CC0), target volume -14 dB with gentle fade-in.
- SFX: selected sounds from 80 CC0 RPG SFX (CC0) for attacks, hurt/death and gold pickup/deposit.
- On the first run only, audio is downloaded and cached to `user://audio_cache`. Later runs reuse the local cache.
