extends AnimatedSprite2D

func _ready() -> void:
	animation_finished.connect(queue_free)
	if not is_playing():
		play("play")
