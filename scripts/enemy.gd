extends CharacterBody2D

const DEATH_FX := preload("res://scenes/effects/enemy_death_explosion.tscn")

@export var speed := 88.0
@export var detection_radius := 360.0
@export var attack_distance := 62.0
@export var damage := 12
@export var max_health := 3
@export var attack_cooldown := 1.5

const ATTACK_ANIMATION_DURATION := 0.50
const ATTACK_HIT_TIME := 0.25

var health := 3
var _home_position := Vector2.ZERO
var _attack_cooldown_timer := 0.0
var _attack_elapsed := 0.0
var _attack_hit_done := false
var _attacking := false
var _dead := false
var _player: Node2D

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	_home_position = global_position

func _physics_process(delta: float) -> void:
	z_index = clampi(int(global_position.y), -4096, 4096)
	if _dead:
		return

	_attack_cooldown_timer = maxf(0.0, _attack_cooldown_timer - delta)

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(_player):
		velocity = Vector2.ZERO
		_play_if_changed("idle")
		return

	if _attacking:
		_process_attack(delta)
		return

	var player_distance := global_position.distance_to(_player.global_position)

	if player_distance <= attack_distance:
		velocity = Vector2.ZERO
		if _attack_cooldown_timer <= 0.0:
			_begin_attack()
		else:
			_play_if_changed("idle")
		return

	var target := _home_position
	var should_move := false
	if player_distance <= detection_radius:
		target = _player.global_position
		should_move = true
	elif global_position.distance_to(_home_position) > 8.0:
		should_move = true

	if should_move:
		var direction := global_position.direction_to(target)
		velocity = direction * speed
		move_and_slide()
		_play_if_changed("run")
		if absf(direction.x) > 0.05:
			sprite.flip_h = direction.x < 0.0
	else:
		velocity = Vector2.ZERO
		_play_if_changed("idle")

func _begin_attack() -> void:
	_attacking = true
	_attack_elapsed = 0.0
	_attack_hit_done = false
	_attack_cooldown_timer = attack_cooldown
	velocity = Vector2.ZERO
	sprite.play("attack")

func _process_attack(delta: float) -> void:
	velocity = Vector2.ZERO
	_attack_elapsed += delta

	if not _attack_hit_done and _attack_elapsed >= ATTACK_HIT_TIME:
		_attack_hit_done = true
		AudioManager.play_sfx("enemy_attack")
		if is_instance_valid(_player) and _player.has_method("take_damage"):
			if global_position.distance_to(_player.global_position) <= attack_distance + 14.0:
				_player.take_damage(damage)

	if _attack_elapsed >= ATTACK_ANIMATION_DURATION:
		_attacking = false
		_play_if_changed("idle")

func _play_if_changed(animation_name: StringName) -> void:
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)

func take_damage(amount: int) -> void:
	if _dead:
		return
	health -= amount
	AudioManager.play_sfx("enemy_hurt")

	sprite.modulate = Color(1.0, 0.25, 0.25, 1.0)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.15)

	if health <= 0:
		AudioManager.play_sfx("enemy_die")
		_spawn_death_fx()
		_dead = true
		collision_layer = 0
		collision_mask = 0
		velocity = Vector2.ZERO
		var death_tween := create_tween()
		death_tween.set_parallel(true)
		death_tween.tween_property(self, "scale", Vector2.ZERO, 0.25)
		death_tween.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.25)
		death_tween.finished.connect(queue_free)

func _spawn_death_fx() -> void:
	var fx := DEATH_FX.instantiate()
	get_tree().current_scene.add_child(fx)
	fx.global_position = global_position + Vector2(0, -32)
