@tool
extends Node2D

const WORLD_SIZE := Vector2(2200, 1400)

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	# Editor-visible handcrafted field. All props are normal scene instances,
	# so this scene can be edited visually without running the game.
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#7fb95a"))

	# Dirt roads through the test village.
	draw_rect(Rect2(1010, 0, 180, 1400), Color("#c8aa67"))
	draw_rect(Rect2(620, 520, 970, 150), Color("#c8aa67"))
	draw_rect(Rect2(840, 930, 520, 125), Color("#c8aa67"))

	# Pond. Collision is a child node in demo_map.tscn.
	draw_circle(Vector2(410, 360), 188.0, Color("#3d718f"))
	draw_circle(Vector2(410, 360), 169.0, Color("#5fa6bd"))
	draw_circle(Vector2(360, 315), 56.0, Color(0.45, 0.78, 0.82, 0.5))

	# Deterministic grass marks: visible in both editor and game.
	var rng := RandomNumberGenerator.new()
	rng.seed = 88421
	for i in range(420):
		var p := Vector2(rng.randi_range(18, int(WORLD_SIZE.x) - 18), rng.randi_range(18, int(WORLD_SIZE.y) - 18))
		if p.distance_to(Vector2(410, 360)) < 205.0:
			continue
		var shade := Color("#6ca24d") if i % 2 == 0 else Color("#91c768")
		draw_rect(Rect2(p, Vector2(3, 7)), shade)
