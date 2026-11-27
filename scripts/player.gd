extends CharacterBody3D

var virtual_move := Vector2.ZERO
var speed := 7.0
var gravity := 20.0
var camera_pivot: Node3D

func _ready() -> void:
	# Collision physique : le personnage ne traverse plus le sol.
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.38
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.9
	add_child(collision)

	# Corps et tenue provisoires de Gojo.
	var coat := MeshInstance3D.new()
	var coat_mesh := BoxMesh.new()
	coat_mesh.size = Vector3(0.82, 1.05, 0.48)
	coat.mesh = coat_mesh
	coat.position.y = 0.95
	var coat_mat := StandardMaterial3D.new()
	coat_mat.albedo_color = Color(0.035, 0.055, 0.11)
	coat_mat.roughness = 0.72
	coat.material_override = coat_mat
	add_child(coat)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.3
	head_mesh.height = 0.6
	head.mesh = head_mesh
	head.position = Vector3(0, 1.95, 0)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.82, 0.68, 0.58)
	head.material_override = skin
	add_child(head)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.32
	hair_mesh.height = 0.48
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 2.18, 0.02)
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.88, 0.93, 1.0)
	hair_mat.roughness = 0.55
	hair.material_override = hair_mat
	add_child(hair)
	# Meches de cheveux blanches pour une silhouette plus proche de Gojo.
	for spike_index in range(5):
		var spike := MeshInstance3D.new()
		var spike_mesh := ConeMesh.new()
		spike_mesh.top_radius = 0.015
		spike_mesh.bottom_radius = 0.105
		spike_mesh.height = 0.38
		spike.mesh = spike_mesh
		spike.material_override = hair_mat
		spike.position = Vector3((float(spike_index) - 2.0) * 0.105, 2.42, 0.02)
		spike.rotation_degrees.z = (float(spike_index) - 2.0) * 13.0
		add_child(spike)

	var blindfold := MeshInstance3D.new()
	var blindfold_mesh := BoxMesh.new()
	blindfold_mesh.size = Vector3(0.58, 0.14, 0.12)
	blindfold.mesh = blindfold_mesh
	blindfold.position = Vector3(0, 1.98, -0.265)
	var blindfold_mat := StandardMaterial3D.new()
	blindfold_mat.albedo_color = Color(0.035, 0.045, 0.075)
	blindfold.material_override = blindfold_mat
	add_child(blindfold)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.6, 0)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 5.5
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 70.0
	arm.add_child(camera)

func set_virtual_move(value: Vector2) -> void:
	virtual_move = value

func _physics_process(delta: float) -> void:
	var keyboard := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): keyboard.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): keyboard.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): keyboard.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): keyboard.y -= 1.0

	var move := virtual_move if virtual_move.length() > 0.1 else keyboard
	move = move.normalized()
	var direction := Vector3(move.x, 0, -move.y)
	if direction.length() > 0.1:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
	else:
		velocity.x = move_toward(velocity.x, 0, speed * delta * 5.0)
		velocity.z = move_toward(velocity.z, 0, speed * delta * 5.0)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
