extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const MOBILE_HUD_SCRIPT = preload("res://scripts/mobile_hud.gd")
const CHARACTER_CREATOR_SCRIPT = preload("res://scripts/character_creator.gd")

var player_instance: CharacterBody3D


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

	var hud := MOBILE_HUD_SCRIPT.new()
	add_child(hud)


func _create_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY

	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.53, 0.68)
	environment.ambient_light_energy = 0.75
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)


func _build_test_area() -> void:
	_create_box(
		"Ground",
		Vector3(100.0, 1.0, 100.0),
		Vector3(0.0, -0.5, 0.0),
		Color(0.16, 0.18, 0.23)
	)

	# Blocs provisoires pour tester les déplacements et les collisions.
	_create_box("Building_A", Vector3(9.0, 13.0, 8.0), Vector3(-15.0, 6.5, -13.0), Color(0.24, 0.28, 0.37))
	_create_box("Building_B", Vector3(8.0, 18.0, 9.0), Vector3(13.0, 9.0, -17.0), Color(0.31, 0.25, 0.30))
	_create_box("Building_C", Vector3(10.0, 11.0, 8.0), Vector3(-20.0, 5.5, 13.0), Color(0.22, 0.31, 0.34))
	_create_box("Building_D", Vector3(8.0, 15.0, 8.0), Vector3(20.0, 7.5, 15.0), Color(0.34, 0.30, 0.23))
	_create_box("Building_E", Vector3(7.0, 9.0, 7.0), Vector3(-4.0, 4.5, -27.0), Color(0.25, 0.29, 0.39))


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
