extends CanvasLayer

var ui_root: Control


func _ready() -> void:
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)
	_build_controls()
	get_viewport().size_changed.connect(_layout_controls)


func _build_controls() -> void:
	var title := Label.new()
	title.text = "JJK RPG  •  PROTOTYPE"
	title.position = Vector2(18.0, 16.0)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(0.9, 0.94, 1.0))
	ui_root.add_child(title)

	_add_action_button("↑", "move_forward", Vector2(74, -166), "up")
	_add_action_button("←", "move_left", Vector2(20, -112), "left")
	_add_action_button("→", "move_right", Vector2(128, -112), "right")
	_add_action_button("↓", "move_back", Vector2(74, -58), "down")
	_add_action_button("SAUT", "jump", Vector2(-166, -150), "jump")
	_add_action_button("ESQ", "dodge", Vector2(-110, -218), "dodge")
	_add_action_button("COURSE", "sprint", Vector2(-110, -82), "sprint")
	_add_action_button("ATTAQUE", "attack", Vector2(-60, -278), "attack")
	_add_action_button("BLEU", "technique_blue", Vector2(-170, -222), "blue")
	_add_action_button("ROUGE", "technique_red", Vector2(-115, -222), "red")
	_add_action_button("VIOLET", "technique_purple", Vector2(-60, -222), "purple")


func _add_action_button(label_text: String, action_name: StringName, offset: Vector2, button_id: String) -> void:
	var button := Button.new()
	button.name = "Touch_" + button_id
	button.text = label_text
	button.custom_minimum_size = Vector2(54, 54)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.095, 0.78)
	style.border_color = Color(0.35, 0.62, 0.95, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)

	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.12, 0.28, 0.55, 0.95)
	button.add_theme_stylebox_override("pressed", pressed_style)

	button.button_down.connect(_press_action.bind(action_name))
	button.button_up.connect(_release_action.bind(action_name))
	button.set_meta("layout_offset", offset)
	button.set_meta("right_side", offset.x < 0.0)
	ui_root.add_child(button)
	_position_button(button)


func _position_button(button: Button) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var offset: Vector2 = button.get_meta("layout_offset")
	var is_right_side: bool = button.get_meta("right_side")
	var button_size := Vector2(54, 54)

	if is_right_side:
		button.position = Vector2(viewport_size.x + offset.x, viewport_size.y + offset.y)
	else:
		button.position = Vector2(offset.x, viewport_size.y + offset.y)
	button.size = button_size


func _layout_controls() -> void:
	for child in ui_root.get_children():
		if child is Button:
			_position_button(child)


func _press_action(action_name: StringName) -> void:
	Input.action_press(action_name)


func _release_action(action_name: StringName) -> void:
	Input.action_release(action_name)
