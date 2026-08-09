extends Control

@export var base_radius := 76.0
@export var knob_radius := 31.0
@export_range(0.0, 0.9, 0.01) var dead_zone := 0.12

var output := Vector2.ZERO
var _knob_offset := Vector2.ZERO
var _active_touch := -1
var _mouse_dragging := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _active_touch == -1:
			_active_touch = event.index
			_update_from_local_position(event.position)
			accept_event()
		elif not event.pressed and event.index == _active_touch:
			_reset_stick()
			accept_event()
		return

	if event is InputEventScreenDrag and event.index == _active_touch:
		_update_from_local_position(event.position)
		accept_event()
		return

	# Mouse support makes the joystick easy to test in the desktop editor.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _active_touch == -1:
			_mouse_dragging = true
			_update_from_local_position(event.position)
		else:
			_mouse_dragging = false
			if _active_touch == -1:
				_reset_stick()
		accept_event()
		return

	if event is InputEventMouseMotion and _mouse_dragging and _active_touch == -1:
		_update_from_local_position(event.position)
		accept_event()

func _update_from_local_position(local_position: Vector2) -> void:
	var center := size * 0.5
	var delta := local_position - center
	_knob_offset = delta.limit_length(base_radius)
	var raw := _knob_offset / maxf(1.0, base_radius)
	output = Vector2.ZERO if raw.length() < dead_zone else raw
	queue_redraw()

func _reset_stick() -> void:
	_active_touch = -1
	_mouse_dragging = false
	output = Vector2.ZERO
	_knob_offset = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5

	# Two soft rings for a PUBG-style floating-stick look without extra assets.
	draw_circle(center, base_radius + 6.0, Color(0.02, 0.04, 0.07, 0.34))
	draw_circle(center, base_radius, Color(0.28, 0.55, 0.82, 0.24))
	draw_arc(center, base_radius, 0.0, TAU, 64, Color(0.68, 0.84, 1.0, 0.55), 3.0, true)

	var knob_center := center + _knob_offset
	draw_circle(knob_center, knob_radius + 4.0, Color(0.02, 0.04, 0.07, 0.42))
	draw_circle(knob_center, knob_radius, Color(0.66, 0.84, 1.0, 0.67))
	draw_arc(knob_center, knob_radius, 0.0, TAU, 48, Color(0.9, 0.96, 1.0, 0.86), 2.0, true)
