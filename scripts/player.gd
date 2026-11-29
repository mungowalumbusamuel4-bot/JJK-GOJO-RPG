extends CharacterBody3D

@export var walk_speed: float = 5.5
@export var run_speed: float = 8.5
@export var jump_velocity: float = 6.5
@export var dodge_speed: float = 13.0
@export var acceleration: float = 24.0
@export var look_sensitivity: float = 0.004
@export var attack_damage: float = 50.0
@export var attack_range: float = 4.5

@onready var camera_pivot: Node3D = $CameraPivot

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var dodge_timer: float = 0.0
var touch_look_index: int = -1
var character_profile: Dictionary = {}
var attack_cooldown: float = 0.0
var blue_cooldown: float = 0.0
var red_cooldown: float = 0.0
var purple_cooldown: float = 0.0

signal progression_changed(level: int, experience: int, required_experience: int, skill_points: int)
var level: int = 1
var experience: int = 0
var skill_points: int = 0
const MAX_LEVEL: int = 100
const MAX_HEALTH: float = 1500.0
var health: float = MAX_HEALTH
var respawn_timer: float = 0.0
var spawn_position: Vector3 = Vector3.ZERO
signal health_changed(current: float, maximum: float)


func _ready() -> void:
	_setup_input_actions()
	spawn_position = global_position
	_emit_progression()
	health_changed.emit(health, MAX_HEALTH)
	_add_boss_title()


func _add_boss_title() -> void:
	var title := Label3D.new()
	title.name = "BossTitle"
	title.text = "BOSS FINAL — SATORU GOJO"
	title.position = Vector3(0.0, 2.8, 0.0)
	title.font_size = 32
	title.modulate = Color(0.55, 0.82, 1.0)
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(title)


func take_damage(amount: float) -> void:
	if amount <= 0.0 or health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, MAX_HEALTH)
	if health <= 0.0:
		respawn_timer = 3.0
		velocity = Vector3.ZERO


func add_experience(amount: int) -> void:
	if amount <= 0 or level >= MAX_LEVEL:
		return
	experience += amount
	while level < MAX_LEVEL and experience >= _experience_to_next_level():
		experience -= _experience_to_next_level()
		level += 1
		skill_points += 1
		# Petite progression automatique des attributs de base.
		attack_damage += 1.0
		walk_speed += 0.03
		run_speed += 0.04
	if level >= MAX_LEVEL:
		experience = 0
	_emit_progression()


func _experience_to_next_level() -> int:
	return level * 100


func _emit_progression() -> void:
	var needed := _experience_to_next_level() if level < MAX_LEVEL else 0
	progression_changed.emit(level, experience, needed, skill_points)


func apply_character_profile(profile: Dictionary) -> void:
	character_profile = profile.duplicate(true)
	var outfit_colors := {
		"Bleu": Color(0.16, 0.38, 0.82),
		"Rouge": Color(0.72, 0.16, 0.20),
		"Noir": Color(0.10, 0.12, 0.17),
		"Vert": Color(0.16, 0.48, 0.31)
	}
	var selected_color: Color = outfit_colors.get(String(profile.get("outfit_color", "Bleu")), Color(0.16, 0.38, 0.82))
	var material := StandardMaterial3D.new()
	material.albedo_color = selected_color
	material.roughness = 0.62
	$Visual.material_override = material


func _physics_process(delta: float) -> void:
	if respawn_timer > 0.0:
		respawn_timer = maxf(0.0, respawn_timer - delta)
		if respawn_timer <= 0.0:
			health = MAX_HEALTH
			global_position = spawn_position
			velocity = Vector3.ZERO
			health_changed.emit(health, MAX_HEALTH)
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	blue_cooldown = maxf(0.0, blue_cooldown - delta)
	red_cooldown = maxf(0.0, red_cooldown - delta)
	purple_cooldown = maxf(0.0, purple_cooldown - delta)

	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
		_perform_attack()
	if Input.is_action_just_pressed("technique_blue"):
		_use_gojo_technique("blue")
	if Input.is_action_just_pressed("technique_red"):
		_use_gojo_technique("red")
	if Input.is_action_just_pressed("technique_purple"):
		_use_gojo_technique("purple")

	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := camera_pivot.global_basis.x * input_vector.x
	direction += camera_pivot.global_basis.z * input_vector.y
	direction.y = 0.0
	direction = direction.normalized()

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	if Input.is_action_just_pressed("dodge") and dodge_timer <= 0.0:
		var dodge_direction := direction
		if dodge_direction.length_squared() < 0.01:
			dodge_direction = -global_basis.z
		dodge_timer = 0.22
		velocity.x = dodge_direction.x * dodge_speed
		velocity.z = dodge_direction.z * dodge_speed

	if dodge_timer > 0.0:
		dodge_timer = maxf(0.0, dodge_timer - delta)
	else:
		var current_speed := run_speed if Input.is_action_pressed("sprint") else walk_speed
		var target_velocity := direction * current_speed
		velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if direction.length_squared() > 0.01:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, minf(1.0, delta * 10.0))
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenTouch:
		var screen_size := get_viewport().get_visible_rect().size
		if event.pressed:
			# La zone de regard reste au-dessus des boutons tactiles à droite.
			if event.position.x > screen_size.x * 0.52 and event.position.y < screen_size.y * 0.62:
				touch_look_index = event.index
		elif event.index == touch_look_index:
			touch_look_index = -1
	elif event is InputEventScreenDrag and event.index == touch_look_index:
		_rotate_camera(event.relative)


func _perform_attack() -> void:
	attack_cooldown = 0.55
	var camera := camera_pivot.find_child("Camera3D", true, false) as Camera3D
	if camera == null:
		return
	var origin := camera.global_position
	var end := origin + (-camera.global_basis.z * attack_range)
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var target := hit.get("collider") as Node
	if target and target.is_in_group("combat_targets") and target.has_method("receive_hit"):
		target.receive_hit(attack_damage, self)


func _use_gojo_technique(technique: String) -> void:
	var cooldown := 0.0
	match technique:
		"blue":
			cooldown = blue_cooldown
		"red":
			cooldown = red_cooldown
		"purple":
			cooldown = purple_cooldown
	if cooldown > 0.0:
		return
	var damages := {"blue": 120.0, "red": 180.0, "purple": 350.0}
	var ranges := {"blue": 10.0, "red": 8.0, "purple": 14.0}
	match technique:
		"blue":
			blue_cooldown = 5.0
		"red":
			red_cooldown = 8.0
		"purple":
			purple_cooldown = 18.0
	_apply_technique_hit(technique, damages[technique], ranges[technique])


func _apply_technique_hit(technique: String, damage: float, range_value: float) -> void:
	var camera := camera_pivot.find_child("Camera3D", true, false) as Camera3D
	if camera == null:
		return
	var origin := camera.global_position
	var end := origin + (-camera.global_basis.z * range_value)
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var target := hit.get("collider") as Node
	if target and target.is_in_group("combat_targets") and target.has_method("receive_technique"):
		target.receive_technique(damage, technique, self)


func _rotate_camera(relative_motion: Vector2) -> void:
	camera_pivot.rotation.y -= relative_motion.x * look_sensitivity
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - relative_motion.y * look_sensitivity, deg_to_rad(-35.0), deg_to_rad(25.0))


func _setup_input_actions() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_forward", KEY_Z)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_Q)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("dodge", KEY_E)
	_add_key_action("attack", KEY_F)
	_add_key_action("technique_blue", KEY_1)
	_add_key_action("technique_red", KEY_2)
	_add_key_action("technique_purple", KEY_3)


func _add_key_action(action_name: StringName, key_code: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing_event in InputMap.action_get_events(action_name):
		if existing_event is InputEventKey and existing_event.physical_keycode == key_code:
			return
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)
