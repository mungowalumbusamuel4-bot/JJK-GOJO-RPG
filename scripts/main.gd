extends Node3D
const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const MOBILE_HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")
const CHARACTER_CREATOR_SCRIPT = preload("res://scripts/character_creator.gd")
const COMBAT_TARGET_SCRIPT = preload("res://scripts/combat_target.gd")
const FINAL_BOSS_SCRIPT = preload("res://scripts/final_boss.gd")
var player_instance: CharacterBody3D
var sun_light: DirectionalLight3D
var world_environment: WorldEnvironment

func _ready() -> void:
	_create_environment()
	_build_test_area()
	_show_character_creator()

func _show_character_creator() -> void:
	var creator = CHARACTER_CREATOR_SCRIPT.new()
	creator.character_confirmed.connect(_start_game)
	add_child(creator)

func _start_game(profile: Dictionary) -> void:
	if player_instance != null:
		return
	player_instance = PLAYER_SCENE.instantiate()
	player_instance.position = Vector3(0.0, 0.05, 7.0)
	add_child(player_instance)
	player_instance.apply_character_profile(profile)
	var hud = MOBILE_HUD_SCRIPT.new()
	hud.quality_selected.connect(_apply_graphics_quality)
	player_instance.progression_changed.connect(hud.update_progression)
	add_child(hud)
	hud.update_progression(player_instance.level, player_instance.experience, player_instance._experience_to_next_level(), player_instance.skill_points)
	player_instance.health_changed.connect(hud.update_player_health)
	hud.update_player_health(player_instance.health, player_instance.MAX_HEALTH)
	_apply_graphics_quality("low")
	_spawn_final_boss(hud)

func _spawn_final_boss(hud: Node) -> void:
	var boss := CharacterBody3D.new()
	boss.name = "FinalCurseBoss"
	boss.set_script(FINAL_BOSS_SCRIPT)
	boss.position = Vector3(35.0, 2.2, -25.0)
	var visual := MeshInstance3D.new()
	visual.name = "Visual"
	var mesh := CapsuleMesh.new()
	mesh.radius = 1.35
	mesh.height = 4.4
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.30, 0.055, 0.20)
	material.roughness = 0.8
	visual.material_override = material
	boss.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 1.35
	shape.height = 4.4
	collision.shape = shape
	boss.add_child(collision)
	var title := Label3D.new()
	title.text = "FLÉAU FINAL — ROI DES OMBRES"
	title.position = Vector3(0.0, 3.2, 0.0)
	title.font_size = 32
	title.modulate = Color(1.0, 0.72, 0.82)
	boss.add_child(title)
	boss.set_target(player_instance)
	boss.health_changed.connect(hud.update_boss_health)
	boss.boss_defeated.connect(hud.show_boss_defeated)
	add_child(boss)

func _apply_graphics_quality(quality: String) -> void:
	# Profils simples : les ombres sont la principale option coûteuse exposée ici.
	if sun_light == null:
		return
	match quality:
		"low":
			sun_light.shadow_enabled = false
			sun_light.light_energy = 0.72
		"medium":
			sun_light.shadow_enabled = false
			sun_light.light_energy = 0.9
		"high":
			sun_light.shadow_enabled = true
			sun_light.light_energy = 1.0
		_:
			sun_light.shadow_enabled = false
			sun_light.light_energy = 0.72

# Éclairage simple pour limiter le coût graphique sur les téléphones modestes.
func _create_environment() -> void:
	world_environment = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.035, 0.045, 0.075)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.53, 0.68)
	environment.ambient_light_energy = 0.8
	world_environment.environment = environment
	add_child(world_environment)
	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun_light.light_energy = 0.9
	sun_light.shadow_enabled = false
	add_child(sun_light)

func _build_test_area() -> void:
	_create_box("Ground", Vector3(100.0, 1.0, 100.0), Vector3(0.0, -0.5, 0.0), Color(0.16, 0.18, 0.23))
	_create_box("Building_A", Vector3(9.0, 13.0, 8.0), Vector3(-15.0, 6.5, -13.0), Color(0.24, 0.28, 0.37))
	_create_box("Building_B", Vector3(8.0, 18.0, 9.0), Vector3(13.0, 9.0, -17.0), Color(0.31, 0.25, 0.30))
	_create_box("Building_C", Vector3(10.0, 11.0, 8.0), Vector3(-20.0, 5.5, 13.0), Color(0.22, 0.31, 0.34))
	_create_box("Building_D", Vector3(8.0, 15.0, 8.0), Vector3(20.0, 7.5, 15.0), Color(0.34, 0.30, 0.23))
	_create_box("Building_E", Vector3(7.0, 9.0, 7.0), Vector3(-4.0, 4.5, -27.0), Color(0.25, 0.29, 0.39))
	_create_training_target()

func _create_box(box_name: String, box_size: Vector3, box_position: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = box_position
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _create_training_target() -> void:
	var target := StaticBody3D.new()
	target.name = "TrainingCurse"
	target.set_script(COMBAT_TARGET_SCRIPT)
	target.position = Vector3(0.0, 1.0, -6.0)
	var visual := MeshInstance3D.new()
	visual.name = "Visual"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.65
	mesh.height = 2.0
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.32, 0.18, 0.42)
	material.roughness = 0.72
	visual.material_override = material
	target.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.65
	shape.height = 2.0
	collision.shape = shape
	target.add_child(collision)
	add_child(target)
