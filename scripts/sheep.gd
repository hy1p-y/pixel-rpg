extends CharacterBody2D

@export var move_speed := 42.0
@export var wander_radius := 120.0
@export var min_idle_time := 1.3
@export var max_idle_time := 3.5

enum State { IDLE, MOVE, GRAZE }

var _state := State.IDLE
var _state_timer := 0.0
var _home := Vector2.ZERO
var _target := Vector2.ZERO
var _rng := RandomNumberGenerator.new()

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("animals")
	_home = global_position
	_rng.randomize()
	_enter_idle()

func _physics_process(delta: float) -> void:
	z_index = clampi(int(global_position.y), -4096, 4096)
	_state_timer -= delta

	match _state:
		State.IDLE:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				if _rng.randf() < 0.35:
					_enter_graze()
				else:
					_enter_move()
		State.GRAZE:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_enter_idle()
		State.MOVE:
			var distance := global_position.distance_to(_target)
			if distance < 8.0 or _state_timer <= 0.0:
				_enter_idle()
			else:
				var direction := global_position.direction_to(_target)
				velocity = direction * move_speed
				move_and_slide()
				if absf(direction.x) > 0.04:
					sprite.flip_h = direction.x < 0.0

func _enter_idle() -> void:
	_state = State.IDLE
	_state_timer = _rng.randf_range(min_idle_time, max_idle_time)
	velocity = Vector2.ZERO
	sprite.play("idle")

func _enter_move() -> void:
	_state = State.MOVE
	var angle := _rng.randf_range(0.0, TAU)
	var distance := _rng.randf_range(35.0, wander_radius)
	_target = _home + Vector2.from_angle(angle) * distance
	_state_timer = maxf(1.5, distance / move_speed + 1.0)
	sprite.play("move")

func _enter_graze() -> void:
	_state = State.GRAZE
	_state_timer = 1.7
	velocity = Vector2.ZERO
	sprite.play("graze")
