extends Control
## Owner: feat/slam-input. Run this scene (F6) to try the three widgets with fake data.
## The opponent here is faked; real stake and bato-bato-pik rules belong to MatchRules.

## Smallest stake the fake opponent accepts, to show the refusal line.
const FAKE_MIN_STAKE := 2
const PAUSE_SECONDS := 1.5

var _tuning := MatchTuning.new()
var _slammer := SlammerData.make(&"demo", "Demo pamato", 0.5, 0.5)

@onready var _fake_stack: ColorRect = %FakeStack
@onready var _slam: SlamInput = %SlamInput
@onready var _stake: StakePicker = %StakePicker
@onready var _hand: HandPicker = %HandPicker


func _ready() -> void:
	_stake.stake_chosen.connect(_on_stake_chosen)
	_hand.hand_chosen.connect(_on_hand_chosen)
	_slam.slam_committed.connect(_on_slam_committed)
	_open_stake()


func _open_stake() -> void:
	_stake.open([
		PogData.make(&"araw", "Araw", PogData.Rarity.COMMON, Color.GOLD),
		PogData.make(&"dagat", "Dagat", PogData.Rarity.COMMON, Color.DODGER_BLUE),
		PogData.make(&"dahon", "Dahon", PogData.Rarity.COMMON, Color.FOREST_GREEN),
		PogData.make(&"apoy", "Apoy", PogData.Rarity.UNCOMMON, Color.ORANGE_RED),
		PogData.make(&"buwan", "Buwan", PogData.Rarity.RARE, Color.LIGHT_STEEL_BLUE),
		PogData.make(&"agila", "Agila", PogData.Rarity.LEGENDARY, Color.SADDLE_BROWN),
	])


func _on_stake_chosen(pogs: Array[PogData]) -> void:
	print("stake_chosen: ", pogs.map(func(pog: PogData) -> String: return pog.display_name))
	if pogs.size() < FAKE_MIN_STAKE:
		_stake.show_refusal("Ang konti naman. Dagdagan mo!")
		return
	_stake.hide()
	_hand.open()


func _on_hand_chosen(hand: MatchEnums.Hand) -> void:
	var other := (randi() % MatchEnums.Hand.size()) as MatchEnums.Hand
	# (player - opponent) mod 3: 0 tie, 1 player wins, 2 opponent wins.
	var result: int = [0, 1, -1][posmod(hand - other, 3)]
	print("hand_chosen: %s vs %s, result %d" % [HandPicker.HAND_NAMES[hand], HandPicker.HAND_NAMES[other], result])
	_hand.show_result(hand, other, result)
	if result == 0:
		return
	await get_tree().create_timer(PAUSE_SECONDS).timeout
	_hand.hide()
	_fake_stack.show()
	_slam.begin(_tuning, _slammer, _fake_stack.get_global_rect())


func _on_slam_committed(attempt: SlamAttempt) -> void:
	print("slam_committed: aim %.2f, power %.2f" % [attempt.aim_accuracy, attempt.power_accuracy])
	await get_tree().create_timer(PAUSE_SECONDS).timeout
	_fake_stack.hide()
	_open_stake()
