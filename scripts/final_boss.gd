extends CharacterBody3D

signal health_changed(current: float, maximum: float)
signal boss_defeated

const MAX_HEALTH: float = 1500.0
@export var move_speed: float = 2.6
@export var attack_damage: float = 18.0
@export var attack_range: float = 2.8
@export var attack_interval: float = 2.0

var health: float = MAX_HEALTH
var player: Node3D
var attack_timer: float = 1.0
var defeated: bool = false
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

func _ready() -> void:
	add_to_group("combat_targets")
	health_changed.emit(health, MAX_HEALTH)

func set_target(value: Node3D) -> void:
	player = value

func _physics_process(delta: float) -> void:
	if defeated or player == null or not is_instance_valid(player):
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	var offset := player.global_position - global_position
	var flat_offset := Vector3(offset.x, 0.0, offset.z)
	var distance := flat_offset.length()
	if distance > attack_range:
		var direction := flat_offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 4.0 * delta)
		attack_timer = maxf(0.0, attack_timer - delta)
		if attack_timer <= 0.0 and player.has_method("take_damage"):
			player.take_damage(attack_damage)
			attack_timer = attack_interval
	move_and_slide()

func receive_hit(amount: float, source: Node3D = null) -> void:
	if defeated or amount <= 0.0:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, MAX_HEALTH)
	if health <= 0.0:
		_defeat(source)

func receive_technique(amount: float, _technique: String, source: Node3D = null) -> void:
	receive_hit(amount, source)

func _defeat(source: Node3D) -> void:
	if defeated:
		return
	defeated = true
	velocity = Vector3.ZERO
	boss_defeated.emit()
	if source != null and source.has_method("add_experience"):
		source.add_experience(1000)
	queue_free()
