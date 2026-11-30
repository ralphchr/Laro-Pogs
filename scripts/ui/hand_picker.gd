class_name HandPicker
extends Control
## Owner: feat/slam-input. Bato-bato-pik before the match (GDD §3.1 step 3).
## Stays open after a result: hide() it, or let the player pick again after a tie.

## The player picked a hand. Buttons stay disabled until open() or a tied show_result().
signal hand_chosen(hand: MatchEnums.Hand)

## Display name of each hand.
const HAND_NAMES: Dictionary[MatchEnums.Hand, String] = {
	MatchEnums.Hand.BATO: "Rock",
	MatchEnums.Hand.PAPEL: "Paper",
	MatchEnums.Hand.GUNTING: "Scissors",
}

## One button per hand, in MatchEnums.Hand order.
@onready var _buttons: Array[Button] = [%Bato, %Papel, %Gunting]
@onready var _result: Label = %Result


func _ready() -> void:
	for hand: MatchEnums.Hand in HAND_NAMES:
		_buttons[hand].pressed.connect(_choose.bind(hand))


## Shows the three hands, ready for a pick.
func open() -> void:
	_result.text = ""
	show()
	_enable()


## result: 1 player wins, -1 opponent wins, 0 tie.
func show_result(player_hand: MatchEnums.Hand, opponent_hand: MatchEnums.Hand, result: int) -> void:
	var verdict := "It's a tie! Again!"
	if result > 0:
		verdict = "You win! You go first."
	elif result < 0:
		verdict = "You lose! They go first."
	_result.text = "You: %s   Them: %s\n%s" % [HAND_NAMES[player_hand], HAND_NAMES[opponent_hand], verdict]
	show()
	if result == 0:
		_enable()
	else:
		_set_disabled(true)


func _enable() -> void:
	_set_disabled(false)
	_buttons[0].grab_focus.call_deferred()


func _set_disabled(disabled: bool) -> void:
	for button: Button in _buttons:
		button.disabled = disabled


func _choose(hand: MatchEnums.Hand) -> void:
	_set_disabled(true)
	hand_chosen.emit(hand)
