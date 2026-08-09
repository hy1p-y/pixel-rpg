# Editing the Tiny Swords map in Godot

Open:

`res://scenes/maps/demo_map.tscn`

The terrain is now made from the Tiny Swords terrain sheets using their intended shoreline/edge pieces. The three editable TileMapLayer nodes are:

- **Ground** — bright grass / shoreline pieces (Tilemap_color1)
- **Paths** — muted medieval path terrain (Tilemap_color4)
- **Water** — water background

On the first time you open `demo_map.tscn`, `demo_map_editor.gd` builds the clean demo terrain if all three layers are empty. Save the scene once (`Ctrl+S`). After that the terrain is ordinary TileMapLayer data and the generator will not overwrite your edits.

## Paint tiles
1. Open `demo_map.tscn` and stay in **2D** mode.
2. Select `Ground`, `Paths`, or `Water` in the Scene tree.
3. Use the TileMap panel at the bottom of Godot to paint/erase tiles.
4. `Ctrl+S` saves your map.

## Place props/entities
- Props: `res://scenes/map_props/`
- Player: `res://scenes/player.tscn`
- Enemy: `res://scenes/enemy.tscn`
- Sheep: `res://scenes/animals/sheep.tscn`
- Gold: `res://scenes/gold.tscn`
- Large asset library: `res://scenes/library/`

Drag scenes from FileSystem into `Props` or `Entities`, then move them with the 2D Move tool.

House3 remains at `(406, 1054)` as requested.


## v0.7 editor notes

- `Water` and `WaterCollision` are locked by default so their map-sized selection area does not block selecting props/entities.
- To edit water: select `Water` in the Scene tree, click the lock icon in the 2D toolbar to unlock it, edit it, then lock it again.
- `Ground` = base grass.
- `GroundVariation` = color2/color3/color5 grass patches. Paint here when you want biome/color variation without destroying the base terrain.
- `Paths` = the muted color4 medieval path.
- `Props` = buildings/trees/rocks/bushes.
- `Entities` = Player, enemies, sheep and gold.

For moving normal objects, select the object under `Props` or `Entities` in the Scene tree first, then use the Move tool (W) in the 2D viewport. Lock the large tile layers whenever you are not painting them.
