extends StaticBody3D
class_name CombatTarget

@export var max_health: float = 100.0
@export var hit_flash_time: float = 0.12

var health: float
var _flash_timer: float = 0.0
var _original_color: Color = Color.WHITE
var _mesh: MeshInstance3D
var _collision: CollisionShape3D
var _respawn_timer: float = 0.0


func _ready() -> void:
	health = max_health
	add_to_group("combat_targets")
	_mesh = find_child("Visual", true, false) as MeshInstance3D
	_collision = find_child("CollisionShape3D", true, false) as CollisionShape3D
	if _mesh and _mesh.material_override is StandardMaterial3D:
		_original_color = (_mesh.material_override as StandardMaterial3D).albedo_color


func receive_hit(amount: float, _source: Node3D = null) -> void:
	if health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	_flash_timer = hit_flash_time
	if health <= 0.0:
		if _source != null and _source.has_method("add_experience"):
			_source.add_experience(50)
		_respawn_timer = 3.0
		visible = false
		if _collision:
			_collision.set_deferred("disabled", true)


func receive_technique(amount: float, technique: String, source: Node3D = null) -> void:
	receive_hit(amount, source)
	if _mesh and _mesh.material_override is StandardMaterial3D:
		var material := _mesh.material_override as StandardMaterial3D
		match technique:
			"blue": material.albedo_color = Color(0.18, 0.48, 1.0)
			"red": material.albedo_color = Color(1.0, 0.18, 0.12)
			"purple": material.albedo_color = Color(0.62, 0.24, 0.88)


func _process(delta: float) -> void:
	if _respawn_timer > 0.0:
		_respawn_timer = maxf(0.0, _respawn_timer - delta)
		if _respawn_timer <= 0.0:
			health = max_health
			visible = true
			if _collision:
				_collision.set_deferred("disabled", false)
			if _mesh and _mesh.material_override is StandardMaterial3D:
				(_mesh.material_override as StandardMaterial3D).albedo_color = _original_color
		return
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		if _mesh and _mesh.material_override is StandardMaterial3D:
			var material := _mesh.material_override as StandardMaterial3D
			material.albedo_color = Color(1.0, 0.55, 0.25) if _flash_timer > 0.0 else _original_color
