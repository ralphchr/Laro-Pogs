class_name Credits
extends MenuScreen
## Owner: feat/onboarding. Who made what. The font line appears only when the font file is present.

@onready var _lines: VBoxContainer = %Lines


## The credit lines. INKORIA is credited only if has_font.
static func lines(has_font: bool) -> Array[String]:
	var out: Array[String] = [
		"Laro, Pogs!",
		"Made with Godot 4. Godot Engine, copyright 2014-present Godot Engine contributors and 2007-2014 Juan Linietsky, Ariel Manzur. MIT licence.",
		"Dialogue Manager by Nathan Hoad, copyright 2022-present Nathan Hoad and Dialogue Manager contributors. MIT licence.",
	]
	if has_font:
		out.append("Interface font: INKORIA.")
	out.append("The pog faces and the sounds are provisional stand-ins.")
	return out


func _ready() -> void:
	super()
	for line: String in lines(FontSetup.load_font() != null):
		_lines.add_child(HowToPlay.make_label(line, &"Small"))
