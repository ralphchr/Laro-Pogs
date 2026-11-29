extends Node
## Owner: feat/match-story. Wires MatchRules, OpponentAI, the UI and StackView into one playable match
## (GDD §3.1): stake → bato-bato-pik → slams in turn → result. It is played against SceneFlow.current_npc;
## without one (F6), a test menu offers the four opponent templates.

## Pacing only; outcomes never depend on these.
const OPPONENT_THINK_TIME := 0.6
const RESULT_PAUSE := 1.2
const SETTLE_PAUSE := 0.4

const STARTING_BAG_SIZE := 12
## GDD §5 safety net: commons given when the Playing bag runs out.
const SAFETY_NET_GIFT := 5

var tuning := MatchTuning.new()
var rules := MatchRules.new(tuning)
var rng := RandomNumberGenerator.new()
## The player's Playing bag.
var bag: Array[PogData] = []
var state: MatchState

var _opponents: Array[OpponentTemplate] = [
	preload("res://data/opponents/newbie.tres"),
	preload("res://data/opponents/steady.tres"),
	preload("res://data/opponents/risky.tres"),
	preload("res://data/opponents/sharp.tres"),
]
var _player_slammer := SlammerData.make(&"starter", "Starter pamato", 0.5, 0.5)
var _npc: NpcData
var _last_slam := ""
var _match_started_ms := 0
var _pogs_made := 0

@onready var _stack_view: StackView = $StackView
@onready var _hud: Label = $UI/Hud
@onready var _menu: Control = $UI/Menu
@onready var _menu_box: VBoxContainer = $UI/Menu/Panel/Box
@onready var _menu_title: Label = $UI/Menu/Panel/Box/Title
@onready var _stake_picker: StakePicker = $UI/StakePicker
@onready var _hand_picker: HandPicker = $UI/HandPicker
@onready var _slam_input: SlamInput = $UI/SlamInput
@onready var _tuning_panel: TuningPanel = $UI/TuningPanel


func _ready() -> void:
	rng.randomize()
	_tuning_panel.bind(tuning)
	_stake_picker.stake_chosen.connect(_on_stake_chosen)
	_hand_picker.hand_chosen.connect(_on_hand_chosen)
	_slam_input.slam_committed.connect(_resolve)
	for i: int in STARTING_BAG_SIZE:
		var rarity := PogData.Rarity.RARE if i == 0 else (PogData.Rarity.UNCOMMON if i < 4 else PogData.Rarity.COMMON)
		_give_pog(rarity)
	if SceneFlow.current_npc != null:
		_challenge(SceneFlow.current_npc)
	else:
		_show_opponent_menu("Laro, Pogs!\nPick an opponent.  (F1: tuning panel)")


## Test mode's NPC: plays like template, with no house rule.
static func stand_in_npc(template: OpponentTemplate) -> NpcData:
	var npc := NpcData.new()
	npc.id = template.id
	npc.display_name = template.display_name
	npc.opponent = template
	return npc


## A match against npc under its area's rules. The stack is still to be built.
static func new_state(npc: NpcData, slammer: SlammerData, stake_per_side: int) -> MatchState:
	var match_state := MatchState.new()
	match_state.opponent = npc.opponent
	match_state.player_slammer = slammer
	match_state.stake_per_side = stake_per_side
	match_state.house_rule = npc.house_rule
	match_state.surface_bonus = npc.surface_bonus
	return match_state


func _show_opponent_menu(title: String) -> void:
	_hud.hide()
	_menu_title.text = title
	for child: Node in _menu_box.get_children():
		if child != _menu_title:
			child.queue_free()
	for template: OpponentTemplate in _opponents:
		var button := Button.new()
		button.text = "%s  (stakes %d–%d)" % [template.display_name, template.min_stake, template.max_stake]
		button.pressed.connect(_challenge.bind(stand_in_npc(template)))
		_menu_box.add_child(button)
	_menu.show()
	(_menu_box.get_child(1) as Button).grab_focus.call_deferred()


func _challenge(npc: NpcData) -> void:
	_npc = npc
	_menu.hide()
	_stack_view.show_stack([])
	_stake_picker.open(bag)


func _on_stake_chosen(pogs: Array[PogData]) -> void:
	var n := pogs.size()
	var opponent := _npc.opponent
	if not OpponentAI.accepts_stake(opponent, n):
		_stake_picker.show_refusal(opponent.refusal_too_small if n < opponent.min_stake else opponent.refusal_too_big)
		return
	_stake_picker.hide()
	for pog: PogData in pogs:
		bag.erase(pog)
	state = new_state(_npc, _player_slammer, n)
	state.stack = rules.build_stack(pogs, OpponentAI.pick_stake_pogs(opponent, n, rng), rng)
	_last_slam = ""
	_stack_view.show_stack(state.stack)
	_hand_picker.open()


func _on_hand_chosen(hand: MatchEnums.Hand) -> void:
	var opponent_hand := OpponentAI.pick_hand(rng)
	var result := MatchRules.bato_bato_pik(hand, opponent_hand)
	_hand_picker.show_result(hand, opponent_hand, result)
	if result == 0:
		return  # Tie: the picker re-enables itself for a replay.
	state.turn = MatchEnums.Side.PLAYER if result > 0 else MatchEnums.Side.OPPONENT
	await get_tree().create_timer(RESULT_PAUSE).timeout
	_hand_picker.hide()
	_match_started_ms = Time.get_ticks_msec()
	_next_turn()


func _next_turn() -> void:
	_update_hud()
	if state.is_over():
		_finish_match()
	elif state.turn == MatchEnums.Side.PLAYER:
		_slam_input.begin(tuning, state.player_slammer, _stack_view.get_stack_screen_rect())
	else:
		await get_tree().create_timer(OPPONENT_THINK_TIME).timeout
		_resolve(OpponentAI.make_attempt(state.opponent, rng))


## One slam by whoever's turn it is, from the slam input or the AI.
func _resolve(attempt: SlamAttempt) -> void:
	var who := "You" if state.turn == MatchEnums.Side.PLAYER else _npc.display_name
	var outcome := rules.resolve_slam(state, attempt, rng)
	_last_slam = "%s: aim %d%%, power %d%% → won %d" % [
			who, roundi(attempt.aim_accuracy * 100), roundi(attempt.power_accuracy * 100), outcome.won.size()]
	_stack_view.play_outcome(outcome)
	await _stack_view.outcome_finished
	_update_hud()
	await get_tree().create_timer(SETTLE_PAUSE).timeout
	_stack_view.show_stack(state.stack)
	_next_turn()


func _finish_match() -> void:
	var seconds := (Time.get_ticks_msec() - _match_started_ms) / 1000.0
	var mine := state.player_won.size()
	var theirs := state.opponent_won.size()
	bag.append_array(state.player_won)
	# Gate metrics (GDD §10): copy these lines from the output to judge match length and win rate.
	print("MATCH opponent=%s n=%d slams=%d seconds=%.1f player=%d opponent=%d" % [
			state.opponent.id, state.stake_per_side, state.slam_count, seconds, mine, theirs])
	var verdict := "Panalo ka!" if mine > theirs else ("Talo ka." if mine < theirs else "Tabla!")
	var gift := ""
	if bag.is_empty():
		for i: int in SAFETY_NET_GIFT:
			_give_pog(PogData.Rarity.COMMON)
		gift = "\nUbos na pogs mo! Kuya gave you %d commons." % SAFETY_NET_GIFT
	_show_opponent_menu("%s  You %d – %d %s  (net %+d)\n%d slams in %.0f s.  Bag: %d pogs.%s\n\nPlay again:" % [
			verdict, mine, theirs, _npc.display_name, mine - state.stake_per_side,
			state.slam_count, seconds, bag.size(), gift])


func _update_hud() -> void:
	_hud.show()
	var turn := "You" if state.turn == MatchEnums.Side.PLAYER else _npc.display_name
	_hud.text = "vs %s   ·   Slam %d   ·   Turn: %s\nYou won %d   ·   %s won %d   ·   Stack %d\n%s" % [
			_npc.display_name, state.slam_count + 1, turn,
			state.player_won.size(), _npc.display_name, state.opponent_won.size(), state.stack.size(),
			_last_slam]


func _give_pog(rarity: PogData.Rarity) -> void:
	_pogs_made += 1
	bag.append(PogData.make(StringName("player_%d" % _pogs_made), "Pog #%d" % _pogs_made, rarity,
			Color.from_hsv(rng.randf(), 0.55, 0.95)))
