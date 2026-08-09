extends Node2D

const WORLD_SIZE := Vector2(2176, 1408)
const VIRTUAL_JOYSTICK_SCRIPT := preload("res://scripts/virtual_joystick.gd")
const AVATAR_TEXTURE := preload("res://assets/tiny_swords/ui/avatar_25.png")

var player: CharacterBody2D
var hp_label: Label
var gold_label: Label
var hp_fill: ColorRect
var carrying_label: Label
var game_over_label: Label
var _game_over := false
var _touch_buttons: Dictionary = {}
var _virtual_joystick

func _ready() -> void:
	_ensure_input_actions()
	_build_world_collisions()
	_find_player()
	_build_hud()
	_build_touch_controls()
	get_viewport().size_changed.connect(_layout_touch_controls)

func _process(_delta: float) -> void:
	if _game_over and Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()

func _find_player() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if not is_instance_valid(player):
		push_error("No Player instance found. Place scenes/player.tscn inside the map's Entities node.")
		return

	player.health_changed.connect(_on_health_changed)
	player.gold_changed.connect(_on_gold_changed)
	player.carrying_gold_changed.connect(_on_carrying_gold_changed)
	player.died.connect(_on_player_died)

	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if is_instance_valid(camera):
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = int(WORLD_SIZE.x)
		camera.limit_bottom = int(WORLD_SIZE.y)

func _build_world_collisions() -> void:
	_add_wall(Vector2(WORLD_SIZE.x * 0.5, -24), Vector2(WORLD_SIZE.x, 48))
	_add_wall(Vector2(WORLD_SIZE.x * 0.5, WORLD_SIZE.y + 24), Vector2(WORLD_SIZE.x, 48))
	_add_wall(Vector2(-24, WORLD_SIZE.y * 0.5), Vector2(48, WORLD_SIZE.y))
	_add_wall(Vector2(WORLD_SIZE.x + 24, WORLD_SIZE.y * 0.5), Vector2(48, WORLD_SIZE.y))

func _add_wall(center: Vector2, wall_size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = center
	wall.collision_layer = 2
	var collider := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = wall_size
	collider.shape = rect
	wall.add_child(collider)
	add_child(wall)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	layer.layer = 20
	add_child(layer)

	var panel := Panel.new()
	panel.position = Vector2(20, 20)
	panel.size = Vector2(400, 100)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.1, 0.84)
	style.border_color = Color("#d7b56d")
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)

	# Compact portrait integrated into the left side of the health HUD.
	# It is intentionally added before the HP bar so the bar can slightly
	# overlap its right edge instead of the portrait floating over the UI.
	var avatar_frame := Panel.new()
	avatar_frame.position = Vector2(10, 18)
	avatar_frame.size = Vector2(60, 60)
	var avatar_style := StyleBoxFlat.new()
	avatar_style.bg_color = Color(0.035, 0.04, 0.055, 0.96)
	avatar_style.border_color = Color(0.72, 0.62, 0.40, 0.95)
	avatar_style.set_border_width_all(2)
	avatar_style.set_corner_radius_all(7)
	avatar_frame.add_theme_stylebox_override("panel", avatar_style)
	avatar_frame.clip_contents = true
	panel.add_child(avatar_frame)

	# Keep the portrait as a sibling of the frame instead of a clipped child.
	# This avoids the blank portrait issue seen with runtime-created nested Controls.
	var avatar := TextureRect.new()
	avatar.name = "PlayerAvatar"
	avatar.texture = AVATAR_TEXTURE
	avatar.position = Vector2(14, 22)
	avatar.size = Vector2(52, 52)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(avatar)

	hp_label = Label.new()
	hp_label.position = Vector2(80, 10)
	hp_label.text = "HP  100 / 100"
	hp_label.add_theme_font_size_override("font_size", 20)
	panel.add_child(hp_label)

	var hp_back := ColorRect.new()
	hp_back.position = Vector2(62, 38)
	hp_back.size = Vector2(270, 18)
	hp_back.color = Color("#3a2027")
	panel.add_child(hp_back)

	hp_fill = ColorRect.new()
	hp_fill.position = Vector2(62, 38)
	hp_fill.size = Vector2(270, 18)
	hp_fill.color = Color("#d94d4d")
	panel.add_child(hp_fill)

	gold_label = Label.new()
	gold_label.position = Vector2(80, 62)
	gold_label.text = "Gold delivered: 0"
	gold_label.add_theme_font_size_override("font_size", 18)
	panel.add_child(gold_label)

	carrying_label = Label.new()
	carrying_label.position = Vector2(235, 65)
	carrying_label.text = "Hands: empty"
	carrying_label.modulate = Color(0.88, 0.88, 0.82, 1.0)
	carrying_label.add_theme_font_size_override("font_size", 14)
	panel.add_child(carrying_label)

	var objective := Label.new()
	objective.position = Vector2(22, 126)
	objective.text = "Carry one gold at a time and return it to House 3."
	objective.modulate = Color(1, 1, 1, 0.78)
	objective.add_theme_font_size_override("font_size", 15)
	layer.add_child(objective)

	game_over_label = Label.new()
	game_over_label.text = "YOU FELL\nPress R to restart"
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 42)
	game_over_label.visible = false
	layer.add_child(game_over_label)
	_layout_game_over()

func _build_touch_controls() -> void:
	var layer := get_node("HUD") as CanvasLayer
	var red := load("res://assets/tiny_swords/ui/red_button.png") as Texture2D
	var red_pressed := load("res://assets/tiny_swords/ui/red_button_pressed.png") as Texture2D

	_virtual_joystick = VIRTUAL_JOYSTICK_SCRIPT.new()
	_virtual_joystick.name = "VirtualJoystick"
	_virtual_joystick.size = Vector2(210, 210)
	layer.add_child(_virtual_joystick)

	_touch_buttons["attack"] = _make_touch_button(layer, "attack", red, red_pressed)
	if is_instance_valid(player) and player.has_method("set_virtual_joystick"):
		player.set_virtual_joystick(_virtual_joystick)
	_layout_touch_controls()

func _make_touch_button(parent: Node, action_name: StringName, normal: Texture2D, pressed: Texture2D) -> TouchScreenButton:
	var button := TouchScreenButton.new()
	button.name = String(action_name).capitalize()
	button.action = action_name
	button.texture_normal = normal
	button.texture_pressed = pressed
	button.scale = Vector2(0.52, 0.52)
	button.modulate = Color(1, 1, 1, 0.72)
	button.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
	var shape := CircleShape2D.new()
	shape.radius = 58.0
	button.shape = shape
	parent.add_child(button)
	return button

func _layout_touch_controls() -> void:
	var size := get_viewport().get_visible_rect().size
	if is_instance_valid(_virtual_joystick):
		_virtual_joystick.position = Vector2(24, size.y - _virtual_joystick.size.y - 18)
	if _touch_buttons.has("attack"):
		_touch_buttons["attack"].position = Vector2(size.x - 118, size.y - 120)
	_layout_game_over()

func _layout_game_over() -> void:
	if not is_instance_valid(game_over_label):
		return
	var size := get_viewport().get_visible_rect().size
	game_over_label.position = Vector2(size.x * 0.5 - 260, size.y * 0.5 - 90)
	game_over_label.size = Vector2(520, 180)

func _on_health_changed(current: int, maximum: int) -> void:
	if not is_instance_valid(hp_label):
		return
	hp_label.text = "HP  %d / %d" % [current, maximum]
	var new_fill_size := hp_fill.size
	new_fill_size.x = 270.0 * (float(current) / maxf(1.0, float(maximum)))
	hp_fill.size = new_fill_size

func _on_gold_changed(amount: int) -> void:
	if is_instance_valid(gold_label):
		gold_label.text = "Gold delivered: %d" % amount

func _on_carrying_gold_changed(carrying: bool) -> void:
	if is_instance_valid(carrying_label):
		carrying_label.text = "Hands: carrying gold" if carrying else "Hands: empty"

func _on_player_died() -> void:
	_game_over = true
	game_over_label.visible = true

func _ensure_input_actions() -> void:
	_add_key_action("move_left", [KEY_A, KEY_LEFT])
	_add_key_action("move_right", [KEY_D, KEY_RIGHT])
	_add_key_action("move_up", [KEY_W, KEY_UP])
	_add_key_action("move_down", [KEY_S, KEY_DOWN])
	_add_key_action("attack", [KEY_SPACE])
	_add_key_action("restart", [KEY_R])

func _add_key_action(action_name: StringName, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var already_exists := false
		for existing in InputMap.action_get_events(action_name):
			if existing is InputEventKey and existing.physical_keycode == key:
				already_exists = true
				break
		if not already_exists:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action_name, event)
