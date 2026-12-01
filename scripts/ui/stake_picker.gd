class_name StakePicker
extends Control
## Owner: feat/slam-input. Choose n and which pogs from the Playing bag (GDD §3.1 step 2).
## Stays open after stake_chosen: hide() it on acceptance, or call show_refusal().

## The player confirmed exactly n pogs (per_n * n under a house rule that stakes more), in bag order.
signal stake_chosen(pogs: Array[PogData])
## The player backed out without staking; the picker is already hidden.
signal cancelled

## Side of a pog's face icon, in pixels.
const SWATCH_SIZE := PogFaces.SIZE

var _bag: Array[PogData] = []
## Pogs each unit of n stands for: 2 under DOUBLE_STACK, where n counts pairs.
var _per_n: int = 1

@onready var _title: Label = %Title
@onready var _amount_label: Label = %AmountLabel
@onready var _list: VBoxContainer = %PogList
@onready var _amount: SpinBox = %Amount
@onready var _less: Button = %Less
@onready var _more: Button = %More
@onready var _auto_pick: Button = %AutoPick
@onready var _confirm: Button = %Confirm
@onready var _refusal: Label = %Refusal


## Indices into bag of up to n pogs, lowest rarity first, bag order within a rarity.
static func auto_pick(bag: Array[PogData], n: int) -> Array[int]:
	var picked: Array[int] = []
	for rarity: int in PogData.Rarity.values():
		for i: int in bag.size():
			if picked.size() < n and bag[i].rarity == rarity:
				picked.append(i)
	return picked


func _ready() -> void:
	_amount.value_changed.connect(_on_amount_changed)
	# A SpinBox's own arrows cannot take focus; these let a controller change n.
	# Its text field would also trap the stick and arrows on the way to them, so only a click enters it.
	_amount.get_line_edit().focus_mode = Control.FOCUS_CLICK
	# Godot's own search can't get past the field, so the row is linked by hand.
	var row: Array[Button] = [_less, _more, _auto_pick]
	for i: int in row.size():
		row[i].focus_neighbor_left = row[i].get_path_to(row[maxi(i - 1, 0)])
		row[i].focus_neighbor_right = row[i].get_path_to(row[mini(i + 1, row.size() - 1)])
	_less.pressed.connect(func() -> void: _amount.value -= 1)
	_more.pressed.connect(func() -> void: _amount.value += 1)
	_auto_pick.pressed.connect(_on_auto_pick)
	_confirm.pressed.connect(_on_confirm)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		accept_event()
		hide()
		cancelled.emit()


## A pog's face art as a picker icon (real face_texture when set, else its drawn face).
static func swatch_icon(pog: PogData) -> Texture2D:
	return PogFaces.texture_for(pog)


## Lists the bag as toggle buttons, with n = 1 and nothing selected. Each n stands for per_n pogs
## (2 under DOUBLE_STACK), so the player picks per_n * n pogs.
func open(bag: Array[PogData], per_n: int = 1) -> void:
	_bag = bag.duplicate()
	_per_n = per_n
	_title.text = "Stake: pick your pogs" if per_n == 1 else "Stake: double stack, %d pogs for each n" % per_n
	_amount_label.text = "Pogs per side (n):" if per_n == 1 else "Pairs per side (n):"
	for child: Node in _list.get_children():
		child.free()
	for pog: PogData in _bag:
		_list.add_child(_make_toggle(pog))
	@warning_ignore("integer_division")
	_amount.max_value = maxi(_bag.size() / per_n, 1)
	_amount.value = 1
	_refusal.text = ""
	_update_confirm()
	show()
	if _list.get_child_count() > 0:
		(_list.get_child(0) as Button).grab_focus.call_deferred()


## Shows an opponent's refusal and lets the player pick again.
func show_refusal(text: String) -> void:
	_refusal.text = text
	show()


func _make_toggle(pog: PogData) -> Button:
	# A CheckBox is a toggle button whose selected state is easy to see in the default theme.
	var button := CheckBox.new()
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_constant_override(&"icon_max_width", SWATCH_SIZE)
	button.icon = swatch_icon(pog)
	button.text = "%s (%s)" % [pog.display_name, str(PogData.Rarity.find_key(pog.rarity)).capitalize()]
	button.toggled.connect(_on_toggle_changed)
	return button


func _on_amount_changed(_value: float) -> void:
	_refusal.text = ""
	_update_confirm()


func _on_toggle_changed(_on: bool) -> void:
	_refusal.text = ""
	_update_confirm()


func _selected() -> Array[PogData]:
	var selected: Array[PogData] = []
	for i: int in _bag.size():
		if (_list.get_child(i) as Button).button_pressed:
			selected.append(_bag[i])
	return selected


func _update_confirm() -> void:
	var count := _selected().size()
	var wanted := int(_amount.value) * _per_n
	_confirm.text = "Confirm (%d/%d)" % [count, wanted]
	_confirm.disabled = count != wanted


func _on_auto_pick() -> void:
	_refusal.text = ""
	var picked := auto_pick(_bag, int(_amount.value) * _per_n)
	for i: int in _bag.size():
		(_list.get_child(i) as Button).button_pressed = i in picked


func _on_confirm() -> void:
	_refusal.text = ""
	stake_chosen.emit(_selected())
