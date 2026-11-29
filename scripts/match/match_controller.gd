extends Node
## Owner: feat/match-story. Wires MatchRules, OpponentAI, the UI and StackView into one playable match
## (GDD §3.1): stake → bato-bato-pik → slams in turn → result. It is played against SceneFlow.current_npc;
## without one (F6), a test menu offers the four opponent templates.

## Pacing only; outcomes never depend on these.
const OPPONENT_THINK_TIME := 0.6
const RESULT_PAUSE := 1.2
const SETTLE_PAUSE := 0.4

const _TEST_MENU_TITLE := "Laro, Pogs!\nPick an opponent.  (F1: tuning panel)"
## How each house rule is worded on screen.
const _HOUSE_RULE_TEXT: Dictionary[MatchEnums.HouseRule, String] = {
	MatchEnums.HouseRule.NONE: "none",
	MatchEnums.HouseRule.TWO_SLAMS: "two slams per turn (dalawang tira)",
	MatchEnums.HouseRule.MISS_HANDS_STACK: "a missed slam hands over the stack (talo ang mintis)",
	MatchEnums.HouseRule.DOUBLE_STACK: "double stack, twice the pogs each (dobleng tore)",
	MatchEnums.HouseRule.CHOOSE_TOP: "you choose which pogs go on top (ikaw ang pipili ng ibabaw)",
	MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS: "two slams per turn, but a miss hands over the stack (dalawang tira, talo ang mintis)",
	MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP: "double stack, and you choose the top (dobleng tore, ikaw ang pipili)",
}

var tuning := MatchTuning.new()
var rules := MatchRules.new(tuning)
var rng := RandomNumberGenerator.new()
var state: MatchState

var _opponents: Array[OpponentTemplate] = [
	preload("res://data/opponents/newbie.tres"),
	preload("res://data/opponents/steady.tres"),
	preload("res://data/opponents/risky.tres"),
	preload("res://data/opponents/sharp.tres"),
]
var _npc: NpcData
## Whether the street sent us here; false in F6 test mode.
var _story := false
var _last_slam := ""
## Said on the result screen when the rule ended the match (a miss under MISS_HANDS_STACK).
var _end_note := ""
var _match_started_ms := 0

@onready var _stack_view: StackView = $StackView
@onready var _hud: Label = $UI/Hud
@onready var _menu: Control = $UI/Menu
@onready var _menu_box: VBoxContainer = $UI/Menu/Panel/Box
@onready var _menu_title: Label = $UI/Menu/Panel/Box/Title
@onready var _stake_picker: StakePicker = $UI/StakePicker
@onready var _top_picker: TopPicker = $UI/TopPicker
@onready var _hand_picker: HandPicker = $UI/HandPicker
@onready var _slam_input: SlamInput = $UI/SlamInput
@onready var _tuning_panel: TuningPanel = $UI/TuningPanel


func _ready() -> void:
	rng.randomize()
	_tuning_panel.bind(tuning)
	_stake_picker.stake_chosen.connect(_on_stake_chosen)
	_top_picker.order_chosen.connect(_begin_match)
	_hand_picker.hand_chosen.connect(_on_hand_chosen)
	_slam_input.slam_committed.connect(_resolve)
	_story = SceneFlow.current_npc != null
	if _story:
		_challenge(SceneFlow.current_npc)
	else:
		if GameState.player_name.is_empty():
			GameState.new_game("Tester")
		_show_opponent_menu(_TEST_MENU_TITLE)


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


## Whether a bag of bag_size pogs covers the smallest stake the opponent accepts under house_rule.
static func can_stake(bag_size: int, template: OpponentTemplate,
		house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE) -> bool:
	return bag_size >= MatchRules.stake_size(house_rule, template.min_stake)


## The area's surface and the rival's house rule, e.g. "Semento · House rule: none".
static func rules_text(npc: NpcData) -> String:
	return "%s · House rule: %s" % [npc.surface_name, _HOUSE_RULE_TEXT[npc.house_rule]]


## What the player reads before staking against npc with bag_size pogs.
static func pre_match_text(npc: NpcData, bag_size: int) -> String:
	var template := npc.opponent
	var smallest := MatchRules.stake_size(npc.house_rule, template.min_stake)
	var text := "vs %s\n%s\nStake: %d–%d pogs per side   ·   Your bag: %d" % [
			npc.display_name, rules_text(npc), smallest,
			MatchRules.stake_size(npc.house_rule, template.max_stake), bag_size]
	if not can_stake(bag_size, template, npc.house_rule):
		text += "\n\nYou need at least %d pogs in your bag." % smallest
	return text


## The result screen's words. line is GameState's safety-net line, usually empty.
static func result_text(opponent_name: String, mine: int, theirs: int, stake_per_side: int,
		line: String, old_title: String, new_title: String) -> String:
	var verdict := "Panalo ka!" if mine > theirs else ("Talo ka." if mine < theirs else "Tabla!")
	var text := "%s  You %d – %d %s  (net %+d)" % [verdict, mine, theirs, opponent_name, mine - stake_per_side]
	if not line.is_empty():
		text += "\n" + line
	if new_title != old_title:
		text += "\nNew title: %s!" % new_title
	return text


func _show_opponent_menu(title: String) -> void:
	var buttons: Dictionary[String, Callable] = {}
	for template: OpponentTemplate in _opponents:
		var label := "%s  (stakes %d–%d)" % [template.display_name, template.min_stake, template.max_stake]
		buttons[label] = _challenge.bind(stand_in_npc(template))
	_show_menu(title, buttons)


## Replaces the menu's buttons (label → what it does). The first one gets focus.
func _show_menu(title: String, buttons: Dictionary[String, Callable]) -> void:
	_hud.hide()
	_menu_title.text = title
	for child: Node in _menu_box.get_children():
		if child != _menu_title:
			# Out of the box at once, so child 1 below is a new button, not one waiting to be freed.
			_menu_box.remove_child(child)
			child.queue_free()
	for label: String in buttons:
		var button := Button.new()
		button.text = label
		button.pressed.connect(buttons[label])
		_menu_box.add_child(button)
	_menu.show()
	(_menu_box.get_child(1) as Button).grab_focus.call_deferred()


## The pre-match screen: the rules, then on to the stake picker or back out.
func _challenge(npc: NpcData) -> void:
	_npc = npc
	_stack_view.show_stack([])
	var buttons: Dictionary[String, Callable] = {}
	if can_stake(GameState.bag.size(), npc.opponent, npc.house_rule):
		buttons["Pick your pogs"] = _open_stake_picker
	buttons["Back to the street" if _story else "Back to the opponents"] = _leave
	_show_menu(pre_match_text(npc, GameState.bag.size()), buttons)


func _open_stake_picker() -> void:
	_menu.hide()
	_stake_picker.open(GameState.bag, MatchRules.stake_size(_npc.house_rule, 1))


## Out of this match: to the street, or to the test menu.
func _leave() -> void:
	if _story:
		SceneFlow.return_to_street()
	else:
		_show_opponent_menu(_TEST_MENU_TITLE)


func _on_stake_chosen(pogs: Array[PogData]) -> void:
	# The picker's n counts pairs under DOUBLE_STACK: the opponent judges n, the match plays every pog.
	@warning_ignore("integer_division")
	var n := pogs.size() / MatchRules.stake_size(_npc.house_rule, 1)
	var opponent := _npc.opponent
	if not OpponentAI.accepts_stake(opponent, n):
		_stake_picker.show_refusal(opponent.refusal_too_small if n < opponent.min_stake else opponent.refusal_too_big)
		return
	_stake_picker.hide()
	if MatchRules.player_orders_top(_npc.house_rule):
		_top_picker.open(pogs)
	else:
		_begin_match(pogs)


## Starts the match with the player's staked pogs, in the order they go on the stack.
func _begin_match(pogs: Array[PogData]) -> void:
	for pog: PogData in pogs:
		GameState.bag.erase(pog)
	state = new_state(_npc, GameState.equipped_slammer, pogs.size())
	state.stack = rules.build_stack(pogs, GameState.opponent_stake(_npc, pogs.size(), rng), rng, state.house_rule)
	_last_slam = ""
	_end_note = ""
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
	if outcome.won.is_empty() and state.is_over():
		# Only MISS_HANDS_STACK can empty the stack while winning nothing.
		_end_note = "Mintis! %s gets the whole stack." % _npc.display_name if who == "You" else "Mintis! You get the whole stack."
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
	# Gate metrics (GDD §10): copy these lines from the output to judge match length and win rate.
	print("MATCH opponent=%s n=%d slams=%d seconds=%.1f player=%d opponent=%d" % [
			state.opponent.id, state.stake_per_side, state.slam_count, seconds, mine, theirs])
	var old_title := GameState.reputation_title()
	var line := GameState.apply_match_result(_npc, state)
	var text := result_text(_npc.display_name, mine, theirs, state.stake_per_side,
			line, old_title, GameState.reputation_title())
	if not _end_note.is_empty():
		text = _end_note + "\n" + text
	if _story:
		GameState.save_game()
		var back: Dictionary[String, Callable] = {"Back to the street": _leave}
		_show_menu(text, back)
	else:
		_show_opponent_menu(text + "\n\nPlay again:")


func _update_hud() -> void:
	_hud.show()
	var turn := "You" if state.turn == MatchEnums.Side.PLAYER else _npc.display_name
	_hud.text = "vs %s   ·   Slam %d   ·   Turn: %s\n%s\nYou won %d   ·   %s won %d   ·   Stack %d\n%s" % [
			_npc.display_name, state.slam_count + 1, turn, rules_text(_npc),
			state.player_won.size(), _npc.display_name, state.opponent_won.size(), state.stack.size(),
			_last_slam]
