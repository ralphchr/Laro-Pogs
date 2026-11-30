class_name MagboboteScreen
extends MenuScreen
## Owner: feat/screens. The magbobote buys all the junk found in the world for common pogs (GDD §5).

## Display names of the junk kinds in GameState.JUNK_VALUES.
const KIND_NAMES: Dictionary[StringName, String] = {
	&"bote": "Bottles",
	&"dyaryo": "Newspapers",
	&"tansan": "Bottle caps",
}

var _count_labels: Dictionary[StringName, Label] = {}

@onready var _junk: GridContainer = %JunkGrid
@onready var _sell_all: Button = %SellAll
@onready var _received_title: Label = %ReceivedTitle
@onready var _received: GridContainer = %Received


func _ready() -> void:
	super()
	_sell_all.pressed.connect(_on_sell_all)
	for kind: StringName in GameState.JUNK_VALUES:
		_add_cell(KIND_NAMES[kind])
		_count_labels[kind] = _add_cell("0")
		_add_cell(commons(GameState.JUNK_VALUES[kind]))


## Opens with nothing received yet.
func open() -> void:
	_show_received([])
	super()


func _refresh() -> void:
	var total := 0
	for kind: StringName in GameState.junk:
		total += GameState.junk[kind]
	for kind: StringName in _count_labels:
		_count_labels[kind].text = str(GameState.junk.get(kind, 0))
	_sell_all.disabled = total <= 0
	if _sell_all.disabled and is_inside_tree() and _sell_all.has_focus():
		(%Close as Button).grab_focus()


func _add_cell(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_junk.add_child(label)
	return label


func _on_sell_all() -> void:
	_show_received(GameState.trade_all_junk())


## shortcut: about 15 pogs fit; past that only a mouse can scroll. Add controller scrolling if
## junk ever respawns.
func _show_received(pogs: Array[PogData]) -> void:
	_received_title.text = "" if pogs.is_empty() else "You got %s:" % commons(pogs.size())
	clear(_received)
	for pog: PogData in pogs:
		_received.add_child(pog_chip(pog))
