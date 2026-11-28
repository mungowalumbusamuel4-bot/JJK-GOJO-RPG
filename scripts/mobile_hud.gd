extends CanvasLayer
signal quality_selected(quality: String)

var ui_root: Control
var settings_panel: PanelContainer
var progression_label: Label
var health_label: Label
var boss_health_label: Label

func _ready() -> void:
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)
	_build_controls()
	get_viewport().size_changed.connect(_layout_controls)

func _build_controls() -> void:
	var title := Label.new()
	title.text = "JJK RPG"
	title.position = Vector2(12.0, 10.0)
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(0.9, 0.94, 1.0))
	ui_root.add_child(title)
	progression_label = Label.new()
	progression_label.position = Vector2(140.0, 10.0)
	progression_label.add_theme_font_size_override("font_size", 13)
	progression_label.add_theme_color_override("font_color", Color(0.9, 0.94, 1.0))
	ui_root.add_child(progression_label)
	health_label = Label.new()
	health_label.position = Vector2(12.0, 60.0)
	health_label.add_theme_font_size_override("font_size", 13)
	health_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.78))
	ui_root.add_child(health_label)
	boss_health_label = Label.new()
	boss_health_label.position = Vector2(12.0, 82.0)
	boss_health_label.add_theme_font_size_override("font_size", 14)
	boss_health_label.add_theme_color_override("font_color", Color(1.0, 0.65, 0.78))
	boss_health_label.visible = false
	ui_root.add_child(boss_health_label)

	var settings_button := Button.new()
	settings_button.text = "PARAMÈTRES"
	settings_button.position = Vector2(12.0, 36.0)
	settings_button.custom_minimum_size = Vector2(112.0, 34.0)
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.pressed.connect(_toggle_settings)
	ui_root.add_child(settings_button)
	_build_settings_panel()

	_add_action_button("↑", "move_forward", Vector2(64, -142), false)
	_add_action_button("←", "move_left", Vector2(12, -92), false)
	_add_action_button("→", "move_right", Vector2(116, -92), false)
	_add_action_button("↓", "move_back", Vector2(64, -42), false)
	_add_action_button("SAUT", "jump", Vector2(-112, -142), true)
	_add_action_button("ESQ", "dodge", Vector2(-58, -142), true)
	_add_action_button("COURSE", "sprint", Vector2(-166, -142), true)
	_add_action_button("ATTAQUE", "attack", Vector2(-58, -88), true)
	_add_action_button("BLEU", "technique_blue", Vector2(-166, -88), true)
	_add_action_button("ROUGE", "technique_red", Vector2(-112, -88), true)
	_add_action_button("VIOLET", "technique_purple", Vector2(-58, -34), true)

func update_player_health(current: float, maximum: float) -> void:
	if health_label:
		health_label.text = "VIE : %d / %d" % [roundi(current), roundi(maximum)]

func update_boss_health(current: float, maximum: float) -> void:
	if boss_health_label:
		boss_health_label.visible = true
		boss_health_label.text = "BOSS FINAL : %d / %d PV" % [roundi(current), roundi(maximum)]

func show_boss_defeated() -> void:
	if boss_health_label:
		boss_health_label.text = "BOSS FINAL VAINCU — +1000 EXP"

func update_progression(level: int, experience: int, required_experience: int, points: int) -> void:
	if progression_label == null:
		return
	if required_experience > 0:
		progression_label.text = "Niv. %d  EXP %d/%d  Points %d" % [level, experience, required_experience, points]
	else:
		progression_label.text = "Niv. MAX 100  Points %d" % points

func _build_settings_panel() -> void:
	settings_panel = PanelContainer.new()
	settings_panel.position = Vector2(12.0, 76.0)
	settings_panel.custom_minimum_size = Vector2(176.0, 0.0)
	settings_panel.visible = false
	settings_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	settings_panel.add_child(column)
	var heading := Label.new()
	heading.text = "QUALITÉ GRAPHIQUE"
	column.add_child(heading)
	_add_quality_button(column, "BASSE (itel A18s)", "low")
	_add_quality_button(column, "MOYENNE", "medium")
	_add_quality_button(column, "HAUTE", "high")
	ui_root.add_child(settings_panel)

func _add_quality_button(parent: VBoxContainer, caption: String, quality: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(160.0, 34.0)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(_choose_quality.bind(quality))
	parent.add_child(button)

func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible

func _choose_quality(quality: String) -> void:
	quality_selected.emit(quality)
	settings_panel.visible = false

func _add_action_button(label_text: String, action_name: StringName, offset: Vector2, right_side: bool) -> void:
	var button := Button.new()
	button.name = "Touch_" + String(action_name)
	button.text = label_text
	button.custom_minimum_size = Vector2(48, 48)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 10)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.095, 0.82)
	style.border_color = Color(0.35, 0.62, 0.95, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.12, 0.28, 0.55, 0.95)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.button_down.connect(_press_action.bind(action_name))
	button.button_up.connect(_release_action.bind(action_name))
	button.set_meta("layout_offset", offset)
	button.set_meta("right_side", right_side)
	ui_root.add_child(button)
	_position_button(button)

func _position_button(button: Button) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var offset: Vector2 = button.get_meta("layout_offset")
	var right_side: bool = button.get_meta("right_side")
	var scale_factor := minf(1.0, minf(viewport_size.x / 480.0, viewport_size.y / 700.0))
	var button_size := Vector2(48.0, 48.0) * scale_factor
	if right_side:
		button.position = Vector2(viewport_size.x + offset.x * scale_factor, viewport_size.y + offset.y * scale_factor) - button_size
	else:
		button.position = Vector2(offset.x * scale_factor, viewport_size.y + offset.y * scale_factor) - Vector2(0.0, button_size.y)
	button.size = button_size

func _layout_controls() -> void:
	for child in ui_root.get_children():
		if child is Button and child.has_meta("layout_offset"):
			_position_button(child)

func _press_action(action_name: StringName) -> void:
	Input.action_press(action_name)

func _release_action(action_name: StringName) -> void:
	Input.action_release(action_name)
