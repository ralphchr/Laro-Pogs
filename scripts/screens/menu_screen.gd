class_name MenuScreen
extends Control
## Owner: feat/screens. What the full-screen menus share: open and close, refresh on
## GameState.changed, controller focus, and the pog and slammer widgets.
## Subclasses override _refresh(), and put their %Close button last so focus prefers the others.

## The player closed the screen; it is already hidden.
signal closed

## Side of a pog's face, in pixels: the drawn faces doubled, so each of their pixels stays square.
const FACE_SIZE := PogFaces.SIZE * 2
const SLAMMER_BAR_SIZE := Vector2(96, 14)
const RARITY_COLORS: Dictionary[PogData.Rarity, Color] = {
	PogData.Rarity.COMMON: Color("6b5844"),
	PogData.Rarity.UNCOMMON: Color("2f6b34"),
	PogData.Rarity.RARE: Color("1f4f9e"),
	PogData.Rarity.LEGENDARY: Color("a34a00"),
}


func _ready() -> void:
	(%Close as Button).pressed.connect(close)
	GameState.changed.connect(_on_state_changed)


## Shows the screen with the current GameState and focuses its first usable button.
func open() -> void:
	show()
	_refresh()
	_focus_first.call_deferred()


## Hides the screen and emits closed.
func close() -> void:
	Audio.play_sfx(Audio.SFX_UI_BACK)
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		accept_event()
		close()


## Rebuilds everything that comes from GameState.
func _refresh() -> void:
	pass


## Containers whose buttons _refresh() rebuilds.
func _rebuilt_lists() -> Array[Node]:
	return []


## A rebuilt list destroys the focused button, which would strand a controller, so focus moves
## to the button now in the same place.
func _on_state_changed() -> void:
	if not visible:
		return
	if self is SariSariScreen: Audio.play_sfx(Audio.SFX_BUY)  # Only a purchase changes things while the store is open.
	var held: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var list: Node = null
	var index := -1
	for candidate: Node in _rebuilt_lists():
		var found := _buttons_in(candidate).find(held)
		if found >= 0:
			list = candidate
			index = found
	_refresh()
	if list == null:
		return
	var buttons := _buttons_in(list)
	if buttons.is_empty():
		_focus_first()
	else:
		(buttons[mini(index, buttons.size() - 1)] as Button).grab_focus()


func _focus_first() -> void:
	if not is_visible_in_tree():
		return
	for node: Node in _buttons_in(self):
		var button := node as BaseButton
		if not button.disabled:
			button.grab_focus()
			return


func _buttons_in(node: Node) -> Array[Node]:
	return node.find_children("*", "BaseButton", true, false)


## Makes left and right go to the same row of the next column that has buttons (or its last row),
## and stay put at the edges. Godot's own search picks whatever is level with a scrolled row.
func _link_columns(columns: Array[Array]) -> void:
	var filled := columns.filter(func(column: Array) -> bool: return not column.is_empty())
	for x: int in filled.size():
		for y: int in filled[x].size():
			var button: Control = filled[x][y]
			var left: Array = filled[maxi(x - 1, 0)]
			var right: Array = filled[mini(x + 1, filled.size() - 1)]
			var to_left: Node = button if x == 0 else left[mini(y, left.size() - 1)]
			var to_right: Node = button if x == filled.size() - 1 else right[mini(y, right.size() - 1)]
			button.focus_neighbor_left = button.get_path_to(to_left)
			button.focus_neighbor_right = button.get_path_to(to_right)


## Empties a container at once, even while one of its buttons is still emitting pressed.
static func clear(container: Node) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()


## "1 common", "5 commons": every price and value is counted in common pogs.
static func commons(count: int) -> String:
	return "%d common%s" % [count, "" if count == 1 else "s"]


## A pog as its face with its name and rarity.
static func pog_chip(pog: PogData) -> HBoxContainer:
	var chip := HBoxContainer.new()
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var face := TextureRect.new()
	face.texture = PogFaces.texture_for(pog)
	# Real art of any size is scaled into the chip.
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(FACE_SIZE, FACE_SIZE)
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_child(face)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override(&"separation", -4)
	chip.add_child(words)
	words.add_child(_clipped_label(pog.display_name))
	var rarity := _clipped_label(str(PogData.Rarity.find_key(pog.rarity)).capitalize())
	rarity.theme_type_variation = &"Small"
	rarity.add_theme_color_override(&"font_color", RARITY_COLORS[pog.rarity])
	words.add_child(rarity)
	return chip


## A slammer's name over its bigat (weight) and gilid (edge) bars.
static func slammer_card(slammer: SlammerData) -> VBoxContainer:
	var card := VBoxContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_child(_clipped_label(slammer.display_name))
	var stats := GridContainer.new()
	stats.columns = 2
	card.add_child(stats)
	for stat: Array in [["Bigat", slammer.bigat], ["Gilid", slammer.gilid]]:
		var label := Label.new()
		label.text = stat[0]
		label.theme_type_variation = &"Small"
		stats.add_child(label)
		var bar := ProgressBar.new()
		bar.max_value = 1.0
		bar.step = 0.01
		bar.value = stat[1]
		bar.show_percentage = false
		bar.custom_minimum_size = SLAMMER_BAR_SIZE
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		stats.add_child(bar)
	return card


## Takes the width it is given and trims, so a long name never widens a column.
static func _clipped_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label
