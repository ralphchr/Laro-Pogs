class_name TuningPanel
extends Control
## Owner: feat/stack-view. Debug panel editing MatchTuning live (GDD §3.3).
## Hidden until F1. Sliders are built from the resource's exported numbers.

## Slider step for floats whose range hint names none.
const FLOAT_STEP := 0.001
const NAME_WIDTH := 180.0
const VALUE_WIDTH := 56.0

var _tuning: MatchTuning


func _ready() -> void:
	(%Print as Button).pressed.connect(_print_values)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_F1:
		visible = not visible
		get_viewport().set_input_as_handled()


## Builds one slider per exported number of `tuning`; edits apply to it immediately.
func bind(tuning: MatchTuning) -> void:
	_tuning = tuning
	for old: Node in %Rows.get_children():
		%Rows.remove_child(old)
		old.queue_free()
	for property: Dictionary in _numeric_properties():
		%Rows.add_child(_make_row(property))


## Every current value as GDScript declarations, ready to paste into MatchTuning's defaults.
func values_text() -> String:
	if _tuning == null:
		return ""
	var lines := PackedStringArray()
	for property: Dictionary in _numeric_properties():
		var key: String = property["name"]
		lines.append("var %s: %s = %s" % [key, type_string(property["type"]), _tuning.get(key)])
	return "\n".join(lines)


func _print_values() -> void:
	print(values_text())
	# A focused button would swallow the next Space press meant for the slam.
	(%Print as Button).release_focus()


func _numeric_properties() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var exported := PROPERTY_USAGE_SCRIPT_VARIABLE | PROPERTY_USAGE_EDITOR
	for property: Dictionary in _tuning.get_property_list():
		if property["usage"] & exported == exported and property["type"] in [TYPE_INT, TYPE_FLOAT]:
			found.append(property)
	return found


func _make_row(property: Dictionary) -> HBoxContainer:
	var key: String = property["name"]
	var type: Variant.Type = property["type"]
	var current: float = _tuning.get(key)

	var title := Label.new()
	title.text = key
	title.custom_minimum_size.x = NAME_WIDTH

	var slider := HSlider.new()
	slider.name = key
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.step = 1.0 if type == TYPE_INT else FLOAT_STEP
	if property["hint"] == PROPERTY_HINT_RANGE:
		var hint := str(property["hint_string"]).split(",")
		slider.min_value = hint[0].to_float()
		slider.max_value = hint[1].to_float()
		if hint.size() > 2 and hint[2].is_valid_float():
			slider.step = hint[2].to_float()
		slider.allow_lesser = hint.has("or_less")
		slider.allow_greater = hint.has("or_greater")
	else:
		slider.min_value = minf(0.0, current * 2.0)
		slider.max_value = maxf(1.0, current * 2.0)
		slider.allow_lesser = true
		slider.allow_greater = true
	slider.value = current

	var readout := Label.new()
	readout.text = str(_tuning.get(key))
	readout.custom_minimum_size.x = VALUE_WIDTH

	# Connected after the initial value, so binding never changes the tuning.
	slider.value_changed.connect(func(value: float) -> void:
		_tuning.set(key, type_convert(value, type))
		readout.text = str(_tuning.get(key)))

	var row := HBoxContainer.new()
	row.add_child(title)
	row.add_child(slider)
	row.add_child(readout)
	return row
