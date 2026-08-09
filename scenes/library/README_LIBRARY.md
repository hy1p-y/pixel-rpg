# Tiny Swords map library

Everything from the original Tiny Swords pack is available under:

`res://assets/tiny_swords/full_pack/`

Ready-to-drag scenes are organized here:

- `buildings/` — all 5 faction colors, 8 building types each.
- `units/` — Blue/Red/Black/Yellow/Purple Pawn, Warrior, Archer, Lancer and Monk editor-visible prefabs.
- `resources/` — wood, meat, gold stones and tools.
- `decorations/` — clouds, water rocks and rubber duck.
- `effects/` — Tiny Swords Particle FX as reusable animated scenes.

Gameplay-ready scenes live outside this library:

- `res://scenes/player.tscn` — playable Blue Pawn, including Gold carry animations.
- `res://scenes/enemy.tscn` — programmed Red Warrior enemy.
- `res://scenes/animals/sheep.tscn` — programmed wandering/grazing sheep.
- `res://scenes/gold.tscn` — one-at-a-time gold pickup.

Drag `.tscn` files from the FileSystem directly onto `demo_map.tscn` in the 2D editor.
