class_name SariSariScreen
extends MenuScreen
## Owner: feat/screens. Aling Bining's sari-sari store: blind packs and slammers, paid in pogs from
## the Playing bag (GDD §5).

## Seconds between bought pogs appearing.
const REVEAL_STEP := 0.45
const REVEAL_FADE := 0.15
## How far a rare or better pog swells when it appears.
const POP_SCALE := Vector2(1.15, 1.15)

## Opens the blind packs. Seed it to make a pack repeatable.
var rng := RandomNumberGenerator.new()

@onready var _bag_value: Label = %BagValue
@onready var _pack_price: Label = %PackPrice
@onready var _buy_pack: Button = %BuyPack
@onready var _reveal: VBoxContainer = %Reveal
@onready var _slammers: VBoxContainer = %SlammerList
@onready var _sold_out: Label = %SoldOut


## True when a bag worth this much can pay the price. An empty bag buys nothing.
static func can_afford(price: int, bag_value: int) -> bool:
	return bag_value > 0 and bag_value >= price


func _ready() -> void:
	super()
	_buy_pack.pressed.connect(_on_buy_pack)


## Opens the store with nothing revealed yet.
func open() -> void:
	clear(_reveal)
	super()


func _refresh() -> void:
	var value := GameState.bag_value()
	var pack_price := GameState.blind_pack_price()
	_bag_value.text = "Your bag is worth %s" % commons(value)
	_pack_price.text = "3 mystery pogs for %s" % commons(pack_price)
	_buy_pack.disabled = not can_afford(pack_price, value)
	clear(_slammers)
	var stock := GameState.slammer_stock()
	_sold_out.visible = stock.is_empty()
	for slammer: SlammerData in stock:
		_slammers.add_child(_slammer_row(slammer, value))
	_link_columns([[_buy_pack], _buttons_in(_slammers)])
	if _buy_pack.disabled and is_inside_tree() and _buy_pack.has_focus():
		_focus_first()


func _rebuilt_lists() -> Array[Node]:
	return [_slammers]


func _slammer_row(slammer: SlammerData, bag_value: int) -> HBoxContainer:
	var price := GameState.slammer_price(slammer)
	var row := HBoxContainer.new()
	row.add_child(slammer_card(slammer))
	var buy_column := VBoxContainer.new()
	buy_column.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(buy_column)
	var price_label := Label.new()
	price_label.text = commons(price)
	price_label.theme_type_variation = &"Small"
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buy_column.add_child(price_label)
	var buy := Button.new()
	buy.text = "Buy"
	buy.disabled = not can_afford(price, bag_value)
	buy.pressed.connect(GameState.buy_slammer.bind(slammer))
	buy_column.add_child(buy)
	return row


func _on_buy_pack() -> void:
	_show_reveal(GameState.buy_blind_pack(rng))


## Replaces the last pack with these pogs, appearing one by one.
func _show_reveal(pogs: Array[PogData]) -> void:
	clear(_reveal)
	for i: int in pogs.size():
		var chip := pog_chip(pogs[i])
		_reveal.add_child(chip)
		if is_inside_tree():
			_animate_reveal(chip, pogs[i].rarity, REVEAL_STEP * (i + 1))


## The tween belongs to the chip, so clearing the list also stops it.
func _animate_reveal(chip: Control, rarity: PogData.Rarity, delay: float) -> void:
	chip.modulate.a = 0.0
	var tween := chip.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(chip, ^"modulate:a", 1.0, REVEAL_FADE)
	if rarity >= PogData.Rarity.RARE:
		tween.tween_callback(func() -> void: chip.pivot_offset = chip.size / 2.0)
		tween.tween_property(chip, ^"scale", POP_SCALE, REVEAL_FADE)
		tween.tween_property(chip, ^"scale", Vector2.ONE, REVEAL_FADE).set_trans(Tween.TRANS_BACK)
