class_name BagScreen
extends MenuScreen
## Owner: feat/screens. The Playing bag, the Album, the owned slammers (GDD §3.3, §5) and the album sets.

@onready var _header: Label = %Header
@onready var _bag_title: Label = %BagTitle
@onready var _bag: VBoxContainer = %BagList
@onready var _album_title: Label = %AlbumTitle
@onready var _album: VBoxContainer = %AlbumList
@onready var _slammers: VBoxContainer = %SlammerList
@onready var _sets: VBoxContainer = %SetsList
@onready var _set_message: Label = %SetMessage


## Shows the screen; a "Set complete" line from before the screen was open is shown now, once.
func open() -> void:
	_set_message.hide()
	super()


func _refresh() -> void:
	var title := GameState.reputation_title()
	_header.text = GameState.player_name
	if not title.is_empty():
		_header.text += " — " + title
	_bag_title.text = "Playing bag (%d)" % GameState.bag.size()
	_album_title.text = "Album (%d)" % GameState.album.size()
	clear(_bag)
	for pog: PogData in _by_rarity(GameState.bag):
		# Each move button sits on the side facing the other list.
		var row := pog_chip(pog)
		row.add_child(_button("To album", GameState.move_to_album.bind(pog)))
		_bag.add_child(row)
	clear(_album)
	for pog: PogData in _by_rarity(GameState.album):
		var row := pog_chip(pog)
		var move := _button("To bag", GameState.move_to_bag.bind(pog))
		row.add_child(move)
		row.move_child(move, 0)
		_album.add_child(row)
	clear(_slammers)
	for slammer: SlammerData in GameState.slammers:
		var row := HBoxContainer.new()
		row.add_child(slammer_card(slammer))
		var equipped := (GameState.equipped_slammer != null
				and GameState.equipped_slammer.id == slammer.id)
		# The equipped one stays focusable, so equipping does not throw controller focus elsewhere.
		var equip := _button("Equipped" if equipped else "Equip", GameState.equip_slammer.bind(slammer))
		equip.toggle_mode = true
		equip.set_pressed_no_signal(equipped)
		row.add_child(equip)
		_slammers.add_child(row)
	_show_sets()
	_link_columns([_buttons_in(_bag), _buttons_in(_album), _buttons_in(_slammers)])


## One row per album set: its name and "have/need", or "Done" once its reward was given.
func _show_sets() -> void:
	var message := GameState.take_set_message()
	if not message.is_empty():
		_set_message.text = message
		_set_message.show()
	clear(_sets)
	var done := GameState.completed_sets()
	for set_id: StringName in AlbumSets.ids():
		var row := HBoxContainer.new()
		row.tooltip_text = "Reward: %s" % AlbumSets.reward_text(set_id)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		var title := Label.new()
		title.text = AlbumSets.title(set_id)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title.mouse_filter = Control.MOUSE_FILTER_PASS
		title.theme_type_variation = &"Small"
		row.add_child(title)
		var progress := GameState.set_progress(set_id)
		var count := Label.new()
		count.mouse_filter = Control.MOUSE_FILTER_PASS
		count.theme_type_variation = &"Small"
		if done.has(set_id):
			count.text = "Done"
			count.add_theme_color_override(&"font_color", RARITY_COLORS[PogData.Rarity.UNCOMMON])
		else:
			count.text = "%d/%d" % [progress.x, progress.y]
		row.add_child(count)
		_sets.add_child(row)


func _rebuilt_lists() -> Array[Node]:
	return [_bag, _album, _slammers]


## A sorted copy, rarest first, then by name. The GameState arrays keep their order.
func _by_rarity(pogs: Array[PogData]) -> Array[PogData]:
	var sorted := pogs.duplicate()
	sorted.sort_custom(func(a: PogData, b: PogData) -> bool:
		if a.rarity != b.rarity:
			return a.rarity > b.rarity
		return a.display_name.naturalnocasecmp_to(b.display_name) < 0)
	return sorted


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(action)
	return button
