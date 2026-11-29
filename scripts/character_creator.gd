extends Control

signal character_confirmed(profile: Dictionary)

var name_input: LineEdit
var gender_select: OptionButton
var grade_select: OptionButton
var outfit_select: OptionButton


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_interface()


func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.035, 0.065, 0.96)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(320.0, 440.0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var title := Label.new()
	title.text = "TU INCARNES LE BOSS FINAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Personnage imposé pour cette partie : Satoru Gojo. Tu incarnes le Boss final."
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)

	_add_field_label(column, "Nom du personnage")
	name_input = LineEdit.new()
	name_input.placeholder_text = "Nom de ton exorciste"
	name_input.text = "Satoru Gojo"
	name_input.editable = false
	column.add_child(name_input)

	_add_field_label(column, "Genre")
	gender_select = OptionButton.new()
	gender_select.add_item("Masculin")
	gender_select.add_item("Féminin")
	column.add_child(gender_select)

	_add_field_label(column, "Grade initial")
	grade_select = OptionButton.new()
	grade_select.add_item("Grade 4")
	grade_select.add_item("Grade 3")
	grade_select.add_item("Grade 2")
	grade_select.add_item("Grade 1")
	grade_select.add_item("Classe spéciale")\n\tgrade_select.select(4)
	column.add_child(grade_select)

	_add_field_label(column, "Couleur provisoire de la tenue")
	outfit_select = OptionButton.new()
	outfit_select.add_item("Bleu")
	outfit_select.add_item("Rouge")
	outfit_select.add_item("Noir")
	outfit_select.add_item("Vert")
	column.add_child(outfit_select)

	var note := Label.new()
	note.text = "La silhouette est temporaire. Le modèle 3D personnalisable sera développé ensuite."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 12)
	column.add_child(note)

	var confirm_button := Button.new()
	confirm_button.text = "CONFIRMER ET COMMENCER"
	confirm_button.custom_minimum_size = Vector2(0.0, 48.0)
	confirm_button.pressed.connect(_confirm_character)
	column.add_child(confirm_button)


func _add_field_label(parent: VBoxContainer, text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 14)
	parent.add_child(label)


func _confirm_character() -> void:
	var chosen_name := "Satoru Gojo"
	if chosen_name.is_empty():
		name_input.text = "Satoru Gojo"
		chosen_name = "Satoru Gojo"

	var profile := {
		"name": "Satoru Gojo",
		"character_id": "satoru_gojo",
		"role": "final_boss",
		"gender": gender_select.get_item_text(gender_select.selected),
		"grade": grade_select.get_item_text(grade_select.selected),
		"outfit_color": outfit_select.get_item_text(outfit_select.selected)
	}
	character_confirmed.emit(profile)
	queue_free()
