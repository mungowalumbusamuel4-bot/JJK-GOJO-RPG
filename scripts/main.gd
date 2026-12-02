extends Node3D

const PLAYER_SCENE = preload("res://scenes/player.tscn")
var player: CharacterBody3D
var status_label: Label
var enemies: Array[Node3D] = []
var enemy_healths: Dictionary = {}
var enemy_bar: ProgressBar
var gojo_health := 100.0
var gojo_bar: ProgressBar
var enemy_attack_cooldown := 0.0
var technique_ready := true
var attack_ready := true
var buildings: Array[MeshInstance3D] = []
var building_damage: Dictionary = {}

func _process(delta: float) -> void:
	if enemy_attack_cooldown > 0.0:
		enemy_attack_cooldown = maxf(0.0, enemy_attack_cooldown - delta)
	if not is_instance_valid(player) or gojo_health <= 0.0:
		return

	# Les fleaux poursuivent Gojo a vitesse moderee, sans calcul physique couteux.
	for spirit in enemies:
		if not is_instance_valid(spirit):
			continue
		var to_player: Vector3 = player.global_position - spirit.global_position
		var distance := to_player.length()
		if distance > 2.0 and distance < 28.0:
			var direction := Vector3(to_player.x, 0.0, to_player.z).normalized()
			spirit.global_position += direction * 1.7 * delta
			spirit.rotation.y = lerp_angle(spirit.rotation.y, atan2(-direction.x, -direction.z), delta * 4.0)
		if distance < 2.8 and enemy_attack_cooldown <= 0.0:
			gojo_health = maxf(0.0, gojo_health - 10.0)
			gojo_bar.value = gojo_health
			enemy_attack_cooldown = 1.2
			if gojo_health <= 0.0:
				status_label.text = "GOJO EST VAINCU — recommence la mission"
			else:
				status_label.text = "Gojo touche ! Vie restante : %d%%" % int(gojo_health)
			break

func _ready() -> void:
	_build_world()
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.95, 5)
	add_child(player)
	_spawn_enemy(Vector3(0, 0, 0))
	_spawn_enemy(Vector3(-7, 0, -9))
	_spawn_enemy(Vector3(8, 0, -13))
	_build_hud()

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.78)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.18, 0.20, 0.30)
	env.fog_density = 0.008
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 0.85
	sun.light_color = Color(0.72, 0.80, 1.0)
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.075, 0.085, 0.12)
	ground.material_override = ground_mat
	add_child(ground)

	var ground_body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(100, 0.2, 100)
	collision.shape = shape
	collision.position.y = -0.1
	ground_body.add_child(collision)
	add_child(ground_body)

	for x in range(-4, 5):
		for z in range(-4, 5):
			if abs(x) < 2 and abs(z) < 2:
				continue
			var building := MeshInstance3D.new()
			var box := BoxMesh.new()
			var height := 4.0 + float((abs(x * 7 + z * 3) % 5)) * 1.5
			box.size = Vector3(5.0, height, 5.0)
			building.mesh = box
			building.position = Vector3(x * 8.0, height / 2.0, z * 8.0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.12, 0.15, 0.23)
			mat.roughness = 0.82
			building.material_override = mat
			add_child(building)
			buildings.append(building)
			building_damage[building] = 0
			# Fenetres lumineuses pour une ambiance de ville nocturne animee.
			for floor_index in range(1, int(height / 1.5)):
				for side in [-1.0, 1.0]:
					var window := MeshInstance3D.new()
					var window_mesh := BoxMesh.new()
					window_mesh.size = Vector3(0.72, 0.42, 0.06)
					window.mesh = window_mesh
					var window_mat := StandardMaterial3D.new()
					window_mat.albedo_color = Color(0.35, 0.55, 0.85)
					window_mat.emission_enabled = true
					window_mat.emission = Color(0.12, 0.25, 0.55)
					window_mat.emission_energy_multiplier = 0.65
					window.material_override = window_mat
					window.position = building.position + Vector3(side * 1.35, -height / 2.0 + floor_index * 1.35, -2.53)
					add_child(window)
	# Bandes de route pour renforcer le decor urbain.
	for lane in range(-2, 3):
		var marking := MeshInstance3D.new()
		var marking_mesh := BoxMesh.new()
		marking_mesh.size = Vector3(0.12, 0.025, 2.2)
		marking.mesh = marking_mesh
		var marking_mat := StandardMaterial3D.new()
		marking_mat.albedo_color = Color(0.65, 0.72, 0.88)
		marking.material_override = marking_mat
		marking.position = Vector3(float(lane) * 2.2, 0.02, -5.0)
		add_child(marking)

func _spawn_enemy(spawn_position: Vector3) -> void:
	var fleau := Node3D.new()
	fleau.name = "Fleau"
	fleau.position = spawn_position
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.65
	capsule.height = 2.0
	body.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.08, 0.22)
	material.emission_enabled = true
	material.emission = Color(0.28, 0.04, 0.38)
	material.emission_energy_multiplier = 0.7
	body.material_override = material
	body.position.y = 1.0
	fleau.add_child(body)
	# Deux cornes stylisees pour distinguer les fleaux
	for side in [-1.0, 1.0]:
		var horn := MeshInstance3D.new()
		var horn_mesh := ConeMesh.new()
		horn_mesh.top_radius = 0.0
		horn_mesh.bottom_radius = 0.16
		horn_mesh.height = 0.65
		horn.mesh = horn_mesh
		var horn_mat := StandardMaterial3D.new()
		horn_mat.albedo_color = Color(0.10, 0.07, 0.12)
		horn_mat.emission_enabled = true
		horn_mat.emission = Color(0.22, 0.03, 0.30)
		horn.material_override = horn_mat
		horn.position = Vector3(side * 0.38, 2.05, 0.0)
		horn.rotation_degrees.z = side * -18.0
		fleau.add_child(horn)
	var eye := MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.12
	eye_mesh.height = 0.24
	eye.mesh = eye_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.15, 0.25)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.05, 0.12)
	eye.material_override = eye_mat
	eye.position = Vector3(0, 1.25, -0.57)
	fleau.add_child(eye)
	add_child(fleau)
	enemies.append(fleau)
	enemy_healths[fleau] = 100.0

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(panel)

	status_label = Label.new()
	status_label.text = "GOJO  |  Mission 1 : Vaincre l'fléau"
	status_label.position = Vector2(24, 18)
	status_label.add_theme_font_size_override("font_size", 20)
	panel.add_child(status_label)

	var gojo_title := Label.new()
	gojo_title.text = "VIE DE GOJO"
	gojo_title.position = Vector2(24, 104)
	panel.add_child(gojo_title)
	gojo_bar = ProgressBar.new()
	gojo_bar.position = Vector2(24, 130)
	gojo_bar.size = Vector2(230, 18)
	gojo_bar.max_value = 100
	gojo_bar.value = gojo_health
	panel.add_child(gojo_bar)

	var hp_title := Label.new()
	hp_title.text = "VIE DU FLÉAU"
	hp_title.position = Vector2(24, 52)
	panel.add_child(hp_title)
	enemy_bar = ProgressBar.new()
	enemy_bar.position = Vector2(24, 78)
	enemy_bar.size = Vector2(230, 18)
	enemy_bar.max_value = 100
	enemy_bar.value = 100.0
	panel.add_child(enemy_bar)

	var directions := [
		["↑", Vector2(100, -150), Vector2(0, 1)],
		["↓", Vector2(100, -55), Vector2(0, -1)],
		["←", Vector2(48, -102), Vector2(-1, 0)],
		["→", Vector2(152, -102), Vector2(1, 0)]
	]
	for item in directions:
		var button := Button.new()
		button.text = item[0]
		button.size = Vector2(54, 54)
		button.anchor_left = 0
		button.anchor_top = 1
		button.position = item[1]
		button.button_down.connect(_on_direction.bind(item[2]))
		button.button_up.connect(_on_stop)
		panel.add_child(button)

	var attack := Button.new()
	attack.text = "ATTAQUER"
	attack.size = Vector2(130, 58)
	attack.anchor_left = 1
	attack.anchor_top = 1
	attack.position = Vector2(-340, -82)
	attack.pressed.connect(_on_attack)
	panel.add_child(attack)

	var technique := Button.new()
	technique.text = "HOLLOW PURPLE"
	technique.size = Vector2(170, 58)
	technique.anchor_left = 1
	technique.anchor_top = 1
	technique.position = Vector2(-198, -82)
	technique.pressed.connect(_on_technique)
	panel.add_child(technique)

func _on_direction(direction: Vector2) -> void:
	if is_instance_valid(player):
		player.set_virtual_move(direction)

func _on_stop() -> void:
	if is_instance_valid(player):
		player.set_virtual_move(Vector2.ZERO)

func _nearest_enemy(max_distance: float) -> Node3D:
	var nearest: Node3D = null
	var best_distance := max_distance
	for spirit in enemies:
		if is_instance_valid(spirit):
			var distance := player.global_position.distance_to(spirit.global_position)
			if distance < best_distance:
				best_distance = distance
				nearest = spirit
	return nearest

func _on_attack() -> void:
	if not attack_ready or not is_instance_valid(player):
		return
	var target := _nearest_enemy(4.5)
	if target == null:
		status_label.text = "Approche-toi d'un fléau !"
		return
	attack_ready = false
	_damage_enemy(target, 20.0)
	await get_tree().create_timer(0.45).timeout
	attack_ready = true

func _on_technique() -> void:
	if not technique_ready or not is_instance_valid(player):
		return
	technique_ready = false
	status_label.text = "HOLLOW PURPLE : impact !"
	for spirit in enemies.duplicate():
		if is_instance_valid(spirit) and player.global_position.distance_to(spirit.global_position) < 12.0:
			_damage_enemy(spirit, 50.0)
	_damage_nearby_buildings(player.global_position, 14.0)
	var orb := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.8
	sphere.height = 1.6
	orb.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.48, 0.12, 0.95, 0.95)
	material.emission_enabled = true
	material.emission = Color(0.42, 0.08, 1.0)
	material.emission_energy_multiplier = 2.5
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	orb.material_override = material
	orb.global_position = player.global_position + Vector3(0, 1.6, -1.5)
	add_child(orb)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(orb, "scale", Vector3(2.8, 2.8, 2.8), 1.0)
	tween.tween_property(orb, "position", orb.position + Vector3(0, 0, -10), 1.0)
	tween.tween_property(material, "albedo_color", Color(0.48, 0.12, 0.95, 0.0), 1.0)
	tween.finished.connect(_finish_technique.bind(orb))

func _damage_enemy(target: Node3D, amount: float) -> void:
	if not is_instance_valid(target) or not enemy_healths.has(target):
		return
	var remaining: float = maxf(0.0, float(enemy_healths[target]) - amount)
	enemy_healths[target] = remaining
	enemy_bar.value = remaining
	if remaining <= 0.0:
		enemies.erase(target)
		enemy_healths.erase(target)
		target.queue_free()
		if enemies.is_empty():
			status_label.text = "MISSION TERMINEE : tous les fléaux sont vaincus !"
		else:
			status_label.text = "Fléau vaincu ! %d fléau(x) restant(s)." % enemies.size()
	else:
		status_label.text = "Fléau touche ! Vie restante : %d%%." % int(remaining)

func _finish_technique(orb: Node) -> void:
	if is_instance_valid(orb):
		orb.queue_free()
	technique_ready = true
	if not enemies.is_empty():
		status_label.text = "GOJO  |  %d fléau(x) restant(s)" % enemies.size()


func _damage_nearby_buildings(origin: Vector3, radius: float) -> void:
	for building in buildings:
		if not is_instance_valid(building):
			continue
		if origin.distance_to(building.global_position) > radius:
			continue
		var stage := int(building_damage.get(building, 0))
		if stage >= 3:
			continue
		stage += 1
		building_damage[building] = stage
		var damaged_material := StandardMaterial3D.new()
		if stage == 1:
			damaged_material.albedo_color = Color(0.20, 0.13, 0.20)
			building.scale = Vector3(1.0, 0.96, 1.0)
		elif stage == 2:
			damaged_material.albedo_color = Color(0.12, 0.075, 0.11)
			building.scale = Vector3(0.94, 0.90, 0.94)
		else:
			damaged_material.albedo_color = Color(0.055, 0.045, 0.075)
			building.scale = Vector3(0.82, 0.72, 0.82)
		building.material_override = damaged_material
	status_label.text = "HOLLOW PURPLE : les batiments proches subissent des degats !"
