class_name TopPicker
extends Control
## Owner: feat/house-rules. CHOOSE_TOP: the player puts their staked pogs in the order they go on the stack.
## Index 0 = top. Stays open after order_chosen: hide() it.

## The player confirmed the order, top pog first.
signal order_chosen(pogs: Array[PogData])

@onready var _list: VBoxContainer = %PogList
@onready var _confirm: Button = %Confirm


func _ready() -> void:
	_confirm.pressed.connect(func() -> void: order_chosen.emit(order()))


## Lists pogs in the order given (first = top of the stack) and focuses the first row's "Down".
func open(pogs: Array[PogData]) -> void:
	for child: Node in _list.get_children():
		child.free()
	for pog: PogData in pogs:
		_list.add_child(_make_row(pog))
	_refresh()
	show()
	_focus_first.call_deferred()


## The pogs as listed now, top first.
func order() -> Array[PogData]:
	var pogs: Array[PogData] = []
	for row: Node in _list.get_children():
		pogs.append(row.get_meta(&"pog") as PogData)
	return pogs


func _focus_first() -> void:
	if _list.get_child_count() > 1:
		(_list.get_child(0).get_node("Down") as Button).grab_focus()
	else:
		_confirm.grab_focus()


func _make_row(pog: PogData) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	row.set_meta(&"pog", pog)
	var swatch := TextureRect.new()
	swatch.texture = StakePicker.swatch_icon(pog)
	# Real art of any size scales cleanly into the row without stretching layout.
	swatch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	swatch.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	swatch.custom_minimum_size = Vector2(StakePicker.SWATCH_SIZE, StakePicker.SWATCH_SIZE)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(swatch)
	var label := Label.new()
	label.name = "Name"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(label)
	for direction: Dictionary in [{"name": "Up", "text": "Up", "step": -1}, {"name": "Down", "text": "Down", "step": 1}]:
		var button := Button.new()
		button.name = direction["name"]
		button.text = direction["text"]
		button.pressed.connect(_move.bind(row, direction["step"]))
		row.add_child(button)
	return row


func _move(row: Control, step: int) -> void:
	var target := clampi(row.get_index() + step, 0, _list.get_child_count() - 1)
	_list.move_child(row, target)
	_refresh()
	if not is_inside_tree():
		return
	# A disabled button cannot keep focus, so hand it to the one that still works.
	var pressed := row.get_node("Up" if step < 0 else "Down") as Button
	(pressed if not pressed.disabled else row.get_node("Down" if step < 0 else "Up") as Button).grab_focus()


## Numbers the rows and disables the buttons that cannot move further.
func _refresh() -> void:
	var last := _list.get_child_count() - 1
	for i: int in _list.get_child_count():
		var row := _list.get_child(i)
		var pog := row.get_meta(&"pog") as PogData
		(row.get_node("Name") as Label).text = "%d. %s (%s)%s" % [
				i + 1, pog.display_name, str(PogData.Rarity.find_key(pog.rarity)).capitalize(),
				"   ← top" if i == 0 else ""]
		(row.get_node("Up") as Button).disabled = i == 0
		(row.get_node("Down") as Button).disabled = i == last
