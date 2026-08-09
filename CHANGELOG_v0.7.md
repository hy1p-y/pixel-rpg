# v0.7

- Fixed Godot 4.7 TouchScreenButton enum assignment.
- Fixed Gold Area2D changing `monitoring` during `body_entered`; now deferred.
- Fixed HUD avatar rendering by moving the TextureRect out of the clipped nested Panel and keeping the HP bar layered above it.
- Locked the map-sized Water and WaterCollision nodes in the editor so they no longer steal normal prop/entity selections.
- Added GroundVariation TileMapLayer using Tiny Swords color2, color3 and color5 terrain palettes.
- Added README notes for map editing and unlocking Water when needed.
