class_name HowToPlay
extends MenuScreen
## Owner: feat/onboarding. The controls as the input map really has them, and the idea of the game.

@onready var _controls: GridContainer = %Controls
@onready var _idea: VBoxContainer = %Idea


func _ready() -> void:
	super()
	for row: Array in Onboarding.CONTROLS:
		_controls.add_child(make_label(row[0], &"Small"))
		_controls.add_child(make_label(Onboarding.bindings_text(row[1]), &"Small"))
	for line: String in Onboarding.IDEA:
		_idea.add_child(make_label(line, &""))


## A wrapping label that takes the width it is given.
static func make_label(text: String, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label
