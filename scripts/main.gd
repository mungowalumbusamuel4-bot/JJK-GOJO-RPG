extends Node3D

const PLAYER_SCENE = preload("res://scenes/player.tscn")
var player: CharacterBody3D
var status_label: Label
var technique_ready := true

func _ready() -> void:
	_build_world()
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.95, 5)
	add_child(player)
	_build_hud()

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.78)
	env.ambient_light_energy = 0.8
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.2
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.19, 0.22, 0.26)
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
			mat.albedo_color = Color(0.22, 0.25, 0.31)
			building.material_override = mat
			add_child(building)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := Control.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(panel)

	status_label = Label.new()
	status_label.text = "GOJO  |  Mission 1 : Exploration"
	status_label.position = Vector2(24, 18)
	status_label.add_theme_font_size_override("font_size", 22)
	panel.add_child(status_label)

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

func _on_technique() -> void:
	if not technique_ready or not is_instance_valid(player):
		return
	technique_ready = false
	status_label.text = "HOLLOW PURPLE : technique en démonstration"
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

func _finish_technique(orb: Node) -> void:
	if is_instance_valid(orb):
		orb.queue_free()
	technique_ready = true
	status_label.text = "GOJO  |  Mission 1 : Exploration"
