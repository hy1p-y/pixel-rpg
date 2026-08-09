@tool
extends Node2D

# Tiny Swords terrain builder.
# The source sheets are terrain pieces, not a sheet of generic repeating tiles.
# We build the demo once when the TileMapLayers are empty. After that you can
# freely paint/edit Ground, Paths and Water in the Godot editor and save them.

const MAP_W := 34
const MAP_H := 22
const GROUND_SOURCE := 0      # Tilemap_color1
const PATH_SOURCE := 3        # Tilemap_color4 (muted medieval path)
const WATER_SOURCE := 5       # Water Background color

@onready var ground: TileMapLayer = $Ground
@onready var ground_variation: TileMapLayer = $GroundVariation
@onready var paths: TileMapLayer = $Paths
@onready var water: TileMapLayer = $Water

func _ready() -> void:
	# Only generate the shipped demo when the layers are empty. This deliberately
	# does NOT overwrite any map edits you make yourself in the editor.
	if ground.get_used_cells().is_empty() and ground_variation.get_used_cells().is_empty() and paths.get_used_cells().is_empty() and water.get_used_cells().is_empty():
		_build_default_terrain()

func _build_default_terrain() -> void:
	ground.clear()
	ground_variation.clear()
	paths.clear()
	water.clear()

	# Water is the true background for the entire map. Tiny Swords shoreline
	# tiles have transparent edges and are intended to sit on top of this.
	for y in range(MAP_H):
		for x in range(MAP_W):
			water.set_cell(Vector2i(x, y), WATER_SOURCE, Vector2i(0, 0), 0)
			ground.set_cell(Vector2i(x, y), GROUND_SOURCE, Vector2i(1, 1), 0)

	_build_pond(Rect2i(2, 2, 5, 4))
	_build_grass_variations()
	_build_paths()

func _build_pond(rect: Rect2i) -> void:
	# Remove land so the water background becomes visible.
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			ground.erase_cell(Vector2i(x, y))

	var left := rect.position.x - 1
	var right := rect.end.x
	var top := rect.position.y - 1
	var bottom := rect.end.y

	# Tiny Swords grass shoreline tiles. These are the matching edge/corner
	# pieces, so the pond becomes one continuous shape rather than visible
	# 64x64 chunks.
	for x in range(rect.position.x, rect.end.x):
		ground.set_cell(Vector2i(x, top), GROUND_SOURCE, Vector2i(1, 2), 0)      # water below
		ground.set_cell(Vector2i(x, bottom), GROUND_SOURCE, Vector2i(1, 0), 0)   # water above
	for y in range(rect.position.y, rect.end.y):
		ground.set_cell(Vector2i(left, y), GROUND_SOURCE, Vector2i(2, 1), 0)     # water right
		ground.set_cell(Vector2i(right, y), GROUND_SOURCE, Vector2i(0, 1), 0)    # water left

	ground.set_cell(Vector2i(left, top), GROUND_SOURCE, Vector2i(2, 2), 0)
	ground.set_cell(Vector2i(right, top), GROUND_SOURCE, Vector2i(0, 2), 0)
	ground.set_cell(Vector2i(left, bottom), GROUND_SOURCE, Vector2i(2, 0), 0)
	ground.set_cell(Vector2i(right, bottom), GROUND_SOURCE, Vector2i(0, 0), 0)

func _build_grass_variations() -> void:
	# Blend several Tiny Swords grass palettes over the base grass so the map
	# does not look like one flat green sheet. The edge/corner pieces have
	# transparency, so the base grass remains visible around each patch.
	_paint_terrain_patch(Rect2i(9, 2, 8, 5), 1)   # lighter spring green
	_paint_terrain_patch(Rect2i(22, 2, 8, 5), 2)  # deeper green
	_paint_terrain_patch(Rect2i(21, 14, 9, 6), 4) # cooler blue-green
	_paint_terrain_patch(Rect2i(2, 15, 6, 5), 1)  # light meadow near House 3

func _paint_terrain_patch(rect: Rect2i, source_id: int) -> void:
	var mask: Dictionary = {}
	_add_rect_to_mask(mask, rect)
	for cell in mask.keys():
		var c: Vector2i = cell
		ground_variation.set_cell(c, source_id, _terrain_atlas_coord(c, mask), 0)

func _terrain_atlas_coord(c: Vector2i, mask: Dictionary) -> Vector2i:
	var up := mask.has(c + Vector2i.UP)
	var down := mask.has(c + Vector2i.DOWN)
	var left := mask.has(c + Vector2i.LEFT)
	var right := mask.has(c + Vector2i.RIGHT)

	if not up and not left:
		return Vector2i(0, 0)
	if not up and not right:
		return Vector2i(2, 0)
	if not down and not left:
		return Vector2i(0, 2)
	if not down and not right:
		return Vector2i(2, 2)
	if not up:
		return Vector2i(1, 0)
	if not down:
		return Vector2i(1, 2)
	if not left:
		return Vector2i(0, 1)
	if not right:
		return Vector2i(2, 1)
	return Vector2i(1, 1)

func _build_paths() -> void:
	var mask: Dictionary = {}
	_add_rect_to_mask(mask, Rect2i(4, 9, 27, 3))   # main village road
	_add_rect_to_mask(mask, Rect2i(5, 9, 4, 11))   # House 3 road / spawn area
	_add_rect_to_mask(mask, Rect2i(15, 5, 3, 7))   # north building spur
	_add_rect_to_mask(mask, Rect2i(21, 5, 3, 7))   # north building spur
	_add_rect_to_mask(mask, Rect2i(27, 8, 3, 4))   # tower spur

	for cell in mask.keys():
		var c: Vector2i = cell
		paths.set_cell(c, PATH_SOURCE, _path_atlas_coord(c, mask), 0)

func _add_rect_to_mask(mask: Dictionary, rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			mask[Vector2i(x, y)] = true

func _path_atlas_coord(c: Vector2i, mask: Dictionary) -> Vector2i:
	var up := mask.has(c + Vector2i.UP)
	var down := mask.has(c + Vector2i.DOWN)
	var left := mask.has(c + Vector2i.LEFT)
	var right := mask.has(c + Vector2i.RIGHT)

	# Narrow strip/end pieces included in the Tiny Swords terrain sheet.
	if up and down and not left and not right:
		return Vector2i(3, 1)
	if left and right and not up and not down:
		return Vector2i(1, 3)
	if up and not down and not left and not right:
		return Vector2i(3, 2)
	if down and not up and not left and not right:
		return Vector2i(3, 0)
	if left and not right and not up and not down:
		return Vector2i(2, 3)
	if right and not left and not up and not down:
		return Vector2i(0, 3)
	if not up and not down and not left and not right:
		return Vector2i(3, 3)

	# Normal 3x3 terrain edges/corners.
	if not up and not left:
		return Vector2i(0, 0)
	if not up and not right:
		return Vector2i(2, 0)
	if not down and not left:
		return Vector2i(0, 2)
	if not down and not right:
		return Vector2i(2, 2)
	if not up:
		return Vector2i(1, 0)
	if not down:
		return Vector2i(1, 2)
	if not left:
		return Vector2i(0, 1)
	if not right:
		return Vector2i(2, 1)
	return Vector2i(1, 1)
