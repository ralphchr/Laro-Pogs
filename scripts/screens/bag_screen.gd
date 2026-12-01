class_name BagScreen
extends MenuScreen
## Owner: feat/screens. The Playing bag, the Album, the owned slammers (GDD §3.3, §5) and the album sets.

const SETS_SCROLL_STEP := 36

@onready var _header: Label = %Header
@onready var _bag_title: Label = %BagTitle
@onready var _bag: VBoxContainer = %BagList
@onready var _album_title: Label = %AlbumTitle
@onready var _album: VBoxContainer = %AlbumList
@onready var _slammers: VBoxContainer = %SlammerList
@onready var _sets_scroll: ScrollContainer = %SetsScroll
@onready var _sets: VBoxContainer = %SetsList
@onready var _set_message: Label = %SetMessage
@onready var _close: Button = %Close


func _ready() -> void:
	super()
	_sets_scroll.gui_input.connect(_on_sets_gui_input)
	_sets_scroll.draw.connect(_draw_sets_focus)
	_sets_scroll.focus_entered.connect(_sets_scroll.queue_redraw)
	_sets_scroll.focus_exited.connect(_sets_scroll.queue_redraw)


## Shows the screen; a "Set complete" line from before the screen was open is shown now, once.
func open() -> void:
	_set_message.hide()
	_sets_scroll.scroll_vertical = 0
	super()


func _input(event: InputEvent) -> void:
	# Handle open_bag before Viewport's built-in ui_focus_next consumes Tab.
	if visible and event.is_action_pressed(&"open_bag") and not event.is_echo():
		accept_event()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"open_bag") and not event.is_echo():
		accept_event()
		close()
		return
	super(event)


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
	var bag_buttons := _buttons_in(_bag)
	var album_buttons := _buttons_in(_album)
	var slammer_buttons := _buttons_in(_slammers)
	_link_columns([bag_buttons, album_buttons, slammer_buttons])
	_link_sets_scroll(bag_buttons, album_buttons, slammer_buttons)


func _link_sets_scroll(bag_buttons: Array[Node], album_buttons: Array[Node], slammer_buttons: Array[Node]) -> void:
	if slammer_buttons.is_empty():
		_sets_scroll.focus_neighbor_top = NodePath()
	else:
		var last_slammer := slammer_buttons.back() as Control
		last_slammer.focus_neighbor_bottom = last_slammer.get_path_to(_sets_scroll)
		_sets_scroll.focus_neighbor_top = _sets_scroll.get_path_to(last_slammer)
	_sets_scroll.focus_neighbor_bottom = _sets_scroll.get_path_to(_close)
	_close.focus_neighbor_top = _close.get_path_to(_sets_scroll)
	var left_col: Array[Node] = album_buttons if not album_buttons.is_empty() else bag_buttons
	if left_col.is_empty():
		_sets_scroll.focus_neighbor_left = _sets_scroll.get_path_to(_sets_scroll)
	else:
		_sets_scroll.focus_neighbor_left = _sets_scroll.get_path_to(left_col.back() as Control)
	_sets_scroll.focus_neighbor_right = _sets_scroll.get_path_to(_sets_scroll)


func _on_sets_gui_input(event: InputEvent) -> void:
	if not _sets_scroll.has_focus():
		return
	if event.is_action_pressed(&"ui_down", true) and _scroll_sets(SETS_SCROLL_STEP):
		_sets_scroll.accept_event()
	elif event.is_action_pressed(&"ui_up", true) and _scroll_sets(-SETS_SCROLL_STEP):
		_sets_scroll.accept_event()


func _scroll_sets(delta: int) -> bool:
	var bar := _sets_scroll.get_v_scroll_bar()
	var max_scroll := maxi(0, int(bar.max_value - bar.page))
	var before := _sets_scroll.scroll_vertical
	var target := clampi(before + delta, 0, max_scroll)
	if target == before:
		return false
	_sets_scroll.scroll_vertical = target
	return _sets_scroll.scroll_vertical != before


func _draw_sets_focus() -> void:
	if _sets_scroll.has_focus():
		var style := get_theme_stylebox(&"focus", &"Button")
		# Inset by the style's expand margin so ScrollContainer.clip_contents doesn't crop the ring.
		var pad := Vector2(style.expand_margin_left, style.expand_margin_top)
		var size := _sets_scroll.size - Vector2(
			style.expand_margin_left + style.expand_margin_right,
			style.expand_margin_top + style.expand_margin_bottom)
		_sets_scroll.draw_style_box(style, Rect2(pad, size))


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
