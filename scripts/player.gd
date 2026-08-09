extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal gold_changed(amount: int)
signal carrying_gold_changed(carrying: bool)
signal died

@export var speed := 190.0
@export var max_health := 100
@export var attack_radius := 95.0
@export var attack_cooldown := 0.42

var health := 100
var gold := 0
var carrying_gold := false
var is_dead := false

var _attack_timer := 0.0
var _invulnerable_timer := 0.0
var _virtual_joystick

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("player")
	health = max_health
	health_changed.emit(health, max_health)
	gold_changed.emit(gold)
	carrying_gold_changed.emit(carrying_gold)

func _physics_process(delta: float) -> void:
	z_index = clampi(int(global_position.y), -4096, 4096)
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_invulnerable_timer = maxf(0.0, _invulnerable_timer - delta)

	if is_dead:
		velocity = Vector2.ZERO
		return

	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if is_instance_valid(_virtual_joystick) and _virtual_joystick.output.length_squared() > 0.001:
		input_vector = _virtual_joystick.output

	velocity = input_vector.limit_length(1.0) * speed
	move_and_slide()
	_update_move_animation(input_vector)

	if Input.is_action_just_pressed("attack"):
		attack()

func _update_move_animation(input_vector: Vector2) -> void:
	var moving := input_vector.length_squared() > 0.001
	var animation_name := ""

	if carrying_gold:
		animation_name = "run_gold" if moving else "idle_gold"
	else:
		animation_name = "run" if moving else "idle"

	if sprite.animation != animation_name:
		sprite.play(animation_name)

	if moving and absf(input_vector.x) > 0.05:
		sprite.flip_h = input_vector.x < 0.0

func set_virtual_joystick(joystick) -> void:
	_virtual_joystick = joystick

func attack() -> void:
	if is_dead or _attack_timer > 0.0:
		return
	_attack_timer = attack_cooldown
	AudioManager.play_sfx("player_attack")

	# Temporary readable hit feedback until weapon-specific Pawn animations are wired.
	sprite.modulate = Color(1.35, 1.35, 1.05, 1.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.14)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and enemy.has_method("take_damage"):
			if global_position.distance_to(enemy.global_position) <= attack_radius:
				enemy.take_damage(1)

func take_damage(amount: int) -> void:
	if is_dead or _invulnerable_timer > 0.0:
		return

	_invulnerable_timer = 0.65
	AudioManager.play_sfx("player_hurt")
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)

	sprite.modulate = Color(1.0, 0.35, 0.35, 1.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.22)

	if health <= 0:
		is_dead = true
		velocity = Vector2.ZERO
		sprite.stop()
		sprite.modulate = Color(0.5, 0.5, 0.5, 1.0)
		died.emit()

func try_pickup_gold() -> bool:
	if is_dead or carrying_gold:
		return false
	carrying_gold = true
	carrying_gold_changed.emit(true)
	if velocity.length_squared() > 1.0:
		sprite.play("run_gold")
	else:
		sprite.play("idle_gold")
	return true

func deposit_carried_gold() -> bool:
	if is_dead or not carrying_gold:
		return false
	carrying_gold = false
	gold += 1
	carrying_gold_changed.emit(false)
	gold_changed.emit(gold)
	if velocity.length_squared() > 1.0:
		sprite.play("run")
	else:
		sprite.play("idle")
	return true

# Kept as a compatibility helper for older scenes/scripts.
func collect_gold(_amount: int = 1) -> void:
	try_pickup_gold()
