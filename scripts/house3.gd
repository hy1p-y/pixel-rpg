@tool
extends StaticBody2D

const DEPOSIT_FX := preload("res://scenes/effects/gold_deposit_dust.tscn")

@export var sort_offset := 0

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var deposit_area := get_node_or_null("DepositArea") as Area2D
	if is_instance_valid(deposit_area):
		deposit_area.body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	z_index = clampi(int(global_position.y) + sort_offset, -4096, 4096)

func _on_body_entered(body: Node) -> void:
	if not body.has_method("deposit_carried_gold"):
		return
	if body.deposit_carried_gold():
		AudioManager.play_sfx("gold_deposit")
		var fx := DEPOSIT_FX.instantiate()
		get_tree().current_scene.add_child(fx)
		fx.global_position = global_position + Vector2(0, 28)
