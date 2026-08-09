@tool
extends StaticBody2D

@export var sort_offset := 0

func _process(_delta: float) -> void:
	z_index = clampi(int(global_position.y) + sort_offset, -4096, 4096)
