class_name MagboboteScreen
extends MenuScreen
## Owner: feat/screens. The magbobote buys all the junk found in the world for common pogs (GDD §5).

## Commons given per item, and the kinds listed. A copy of feat/slice-logic's table for display
## only; GameState.trade_all_junk() decides what is really paid.
const COMMONS_PER_ITEM: Dictionary[StringName, int] = {&"bote": 2, &"dyaryo": 1, &"tansan": 1}
const KIND_NAMES: Dictionary[StringName, String] = {
	&"bote": "Bote (bottles)",
	&"dyaryo": "Dyaryo (newspapers)",
	&"tansan": "Tansan (bottle caps)",
}

var _count_labels: Dictionary[StringName, Label] = {}

@onready var _junk: GridContainer = %JunkGrid
@onready var _sell_all: Button = %SellAll
@onready var _received_title: Label = %ReceivedTitle
@onready var _received: GridContainer = %Received


func _ready() -> void:
	super()
	_sell_all.pressed.connect(_on_sell_all)
	for kind: StringName in COMMONS_PER_ITEM:
		_add_cell(KIND_NAMES[kind])
		_count_labels[kind] = _add_cell("0")
		_add_cell(commons(COMMONS_PER_ITEM[kind]))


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
