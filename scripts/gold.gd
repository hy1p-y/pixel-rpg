extends Area2D

const PICKUP_FX := preload("res://scenes/effects/gold_pickup_dust.tscn")

var _base_y := 0.0
var _time := 0.0

func _ready() -> void:
	_base_y = position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	position.y = _base_y + sin(_time * 2.6) * 4.0

func _on_body_entered(body: Node) -> void:
	if not body.has_method("try_pickup_gold"):
		return
	if not body.try_pickup_gold():
		return

	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	AudioManager.play_sfx("gold_pickup")
	_spawn_fx()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.35, 1.35), 0.12)
	tween.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.12)
	tween.finished.connect(queue_free)

func _spawn_fx() -> void:
	var fx := PICKUP_FX.instantiate()
	get_tree().current_scene.add_child(fx)
	fx.global_position = global_position
