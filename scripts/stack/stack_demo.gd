class_name StackDemo
extends Node
## F6 demo for judging the slam animation: Space plays a random fake outcome.

const STACK_SIZE := 10
## Seconds the landed pogs stay in view before the remaining stack is shown.
const LOOK_TIME := 1.2
## A landing's share of this list is its chance in a fake outcome.
const FAKE_LANDINGS: Array[MatchEnums.Landing] = [
	MatchEnums.Landing.FACE_DOWN,
	MatchEnums.Landing.FACE_DOWN,
	MatchEnums.Landing.FACE_DOWN,
	MatchEnums.Landing.FACE_UP,
	MatchEnums.Landing.FACE_UP,
	MatchEnums.Landing.EDGE,
	MatchEnums.Landing.KNOCKED_AWAY,
]

## Drives the fake outcomes.
var rng := RandomNumberGenerator.new()

var _stack: Array[PogData] = []
var _busy := false


func _ready() -> void:
	($TuningPanel as TuningPanel).bind(MatchTuning.new())
	_show_stack()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept") and not _busy:
		_slam()
	elif event is InputEventKey and event.pressed and not event.echo and not _busy:
		match (event as InputEventKey).keycode:
			KEY_M:
				_slam(_miss_outcome(MatchEnums.Side.PLAYER))
			KEY_O:
				_slam(_miss_outcome(MatchEnums.Side.OPPONENT))


func _slam(outcome: SlamOutcome = null) -> void:
	_busy = true
	var view := $StackView as StackView
	if outcome == null:
		outcome = _fake_outcome()
	view.play_outcome(outcome)
	await view.outcome_finished
	await get_tree().create_timer(LOOK_TIME).timeout
	for pog: PogData in outcome.won + outcome.handed_over:
		_stack.erase(pog)
	_show_stack()
	_busy = false


## Shows what is left, starting a fresh stack once it is empty.
func _show_stack() -> void:
	if _stack.is_empty():
		for i: int in STACK_SIZE:
			var color := Color.from_hsv(float(i) / STACK_SIZE, 0.75, 0.9)
			_stack.append(PogData.make(StringName("demo_%d" % i), "Demo %d" % i, PogData.Rarity.COMMON, color))
	($StackView as StackView).show_stack(_stack)


func _fake_outcome() -> SlamOutcome:
	var outcome := SlamOutcome.new()
	outcome.attempt = SlamAttempt.make(rng.randf(), rng.randf())
	outcome.stack_before = _stack.duplicate()
	for pog: PogData in _stack:
		var landing := FAKE_LANDINGS[rng.randi_range(0, FAKE_LANDINGS.size() - 1)]
		outcome.landings.append(landing)
		if landing != MatchEnums.Landing.FACE_DOWN:
			outcome.won.append(pog)
	return outcome


## A miss under MISS_HANDS_STACK: nothing won, the whole stack handed to the other side.
func _miss_outcome(slammer: MatchEnums.Side) -> SlamOutcome:
	var outcome := SlamOutcome.new()
	outcome.slammer_side = slammer
	outcome.attempt = SlamAttempt.make(rng.randf(), rng.randf())
	outcome.stack_before = _stack.duplicate()
	outcome.landings.resize(_stack.size())
	outcome.landings.fill(MatchEnums.Landing.FACE_DOWN)
	outcome.handed_over = _stack.duplicate()
	return outcome
