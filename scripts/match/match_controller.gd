extends Node
## Owner: feat/match-story. Wires MatchRules, OpponentAI, the UI and StackView into one playable match
## (GDD §3.1): stake → bato-bato-pik → slams in turn → result. It is played against SceneFlow.current_npc;
## without one (F6), a test menu offers the four opponent templates.

## Pacing only; outcomes never depend on these.
const OPPONENT_THINK_TIME := 0.6
const RESULT_PAUSE := 1.2
const SETTLE_PAUSE := 0.4
## Size of the first-time hint strip, in pixels.
const HINT_HEIGHT := 56.0
const HINT_MARGIN := 24.0

const _TEST_MENU_TITLE := "Laro, Pogs!\nPick an opponent.  (F1: tuning panel)"
## The fiesta tournament is played on the plaza's long table: no house rule, no surface bonus.
const _TOURNAMENT_SURFACE := "Plaza table"
## Said above the rules when a rival is played again after the fiesta tournament was won (GDD §6).
const _REMATCH_TEXT := "Harder rematch (you won the fiesta)"
## How each house rule is worded on screen.
const _HOUSE_RULE_TEXT: Dictionary[MatchEnums.HouseRule, String] = {
	MatchEnums.HouseRule.NONE: "none",
	MatchEnums.HouseRule.TWO_SLAMS: "two slams per turn",
	MatchEnums.HouseRule.MISS_HANDS_STACK: "a missed slam hands over the stack",
	MatchEnums.HouseRule.DOUBLE_STACK: "double stack, twice the pogs each",
	MatchEnums.HouseRule.CHOOSE_TOP: "you choose which pogs go on top",
	MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS: "two slams per turn, but a miss hands over the stack",
	MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP: "double stack, and you choose the top",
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
## Whether this is a fiesta tournament round: staked pogs come back and no rival flag is set.
var _tournament := false
## Whether this is the harder post-game rematch against a rival (see effective_rules).
var _rematch := false
## The player's own pogs taken out of the bag for this match.
var _staked: Array[PogData] = []
## Commons the kagawad lends so a thin bag can still meet a tournament stake. Never kept.
var _lent: Array[PogData] = []
var _last_slam := ""
## Said on the result screen when the rule ended the match (a miss under MISS_HANDS_STACK).
var _end_note := ""
var _match_started_ms := 0
## The first-time hint line, made when first needed.
var _hint: Label
## Whether the menu on screen has the leave button (not the test menu's opponent list).
var _menu_has_leave := false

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
	Audio.play_music(Audio.MUSIC_MATCH)
	rng.randomize()
	_tuning_panel.bind(tuning)
	_stake_picker.stake_chosen.connect(_on_stake_chosen)
	_stake_picker.cancelled.connect(_on_stake_cancelled)
	_top_picker.order_chosen.connect(_begin_match)
	_hand_picker.hand_chosen.connect(_on_hand_chosen)
	_slam_input.slam_committed.connect(_resolve)
	_story = SceneFlow.current_npc != null
	_tournament = _story and SceneFlow.tournament_match and GameState.tournament != null
	if _tournament:
		_lent = lent_pogs(GameState.bag.size(), SceneFlow.current_npc.opponent)
		_challenge(tournament_npc(SceneFlow.current_npc))
	elif _story:
		var won := GameState.has_flag(Tournament.WON_FLAG)
		_rematch = has_rematch(SceneFlow.current_npc) and won
		_challenge(effective_rules(SceneFlow.current_npc, won))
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


## Whether npc has a harder post-game version of its rule or its opponent (GDD §6).
static func has_rematch(npc: NpcData) -> bool:
	return npc.postgame_house_rule != MatchEnums.HouseRule.NONE or npc.postgame_opponent != null


## The NPC to play: after the fiesta tournament is won, its post-game rule and opponent where it has
## them (a NONE rule or a null opponent keeps the normal one). Returns npc itself if nothing changes.
## Winning again sets no new flag: GameState.apply_match_result still sees the same id.
static func effective_rules(npc: NpcData, won_tournament: bool) -> NpcData:
	if not won_tournament or not has_rematch(npc):
		return npc
	var harder := npc.duplicate() as NpcData
	if npc.postgame_house_rule != MatchEnums.HouseRule.NONE:
		harder.house_rule = npc.postgame_house_rule
	if npc.postgame_opponent != null:
		harder.opponent = npc.postgame_opponent
	return harder


## The same resident as a tournament opponent: their way of playing, on the plaza's table.
static func tournament_npc(npc: NpcData) -> NpcData:
	var entrant := npc.duplicate() as NpcData
	entrant.house_rule = MatchEnums.HouseRule.NONE
	entrant.surface_name = _TOURNAMENT_SURFACE
	entrant.surface_bonus = 0.0
	return entrant


## The commons to lend so a bag of bag_size pogs reaches the opponent's smallest stake. The player may
## have spent the bag between rounds, and a tournament round can't be skipped.
static func lent_pogs(bag_size: int, template: OpponentTemplate) -> Array[PogData]:
	return PogCatalogue.commons(maxi(template.min_stake - bag_size, 0))


## Moves the staked pogs out of the bag and returns the ones that came from it (lent ones never did).
static func take_stake(bag: Array[PogData], pogs: Array[PogData]) -> Array[PogData]:
	var taken: Array[PogData] = []
	for pog: PogData in pogs:
		if bag.has(pog):
			bag.erase(pog)
			taken.append(pog)
	return taken


## Ends a tournament round (GDD §6): the staked pogs go back to the bag, the opponent keeps its own,
## and a won or lost match advances the bracket. A tie moves nothing and the round is played again.
## Returns the line for the result screen.
static func settle_tournament_match(staked: Array[PogData], mine: int, theirs: int) -> String:
	GameState.bag.append_array(staked)
	if mine == theirs:
		return "The round is played again."
	return GameState.apply_tournament_result(mine > theirs)


## The tournament result screen's words. line is what settle_tournament_match returned, and run is
## the tournament the match belonged to.
static func tournament_result_text(opponent_name: String, mine: int, theirs: int, line: String,
		run: Tournament) -> String:
	var verdict := "You win!" if mine > theirs else ("You lose." if mine < theirs else "It's a tie!")
	var text := "%s  You %d – %d %s\n%s" % [verdict, mine, theirs, opponent_name, line]
	if run.player_won():
		text += "\nPrize: %s (legendary pog, in your album) and %s (slammer)." % [
				run.prize_pog().display_name, run.prize_slammer().display_name]
	return text + "\nEveryone's staked pogs go back."


## How far the hint for flag sits above its usual place: the slam hint clears the power meter.
static func hint_lift(flag: StringName) -> float:
	if flag != &"hint_slam":
		return 0.0
	return SlamInput.METER_BOTTOM_MARGIN + SlamInput.METER_SIZE.y + SlamInput.MARKER_OVERHANG


## Whether a bag of bag_size pogs covers the smallest stake the opponent accepts under house_rule.
static func can_stake(bag_size: int, template: OpponentTemplate,
		house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE) -> bool:
	return bag_size >= MatchRules.stake_size(house_rule, template.min_stake)


## The area's surface and the rival's house rule, e.g. "Concrete · House rule: none".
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
	var verdict := "You win!" if mine > theirs else ("You lose." if mine < theirs else "It's a tie!")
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
	_menu_has_leave = buttons.has(_leave_label())
	_menu.show()
	(_menu_box.get_child(1) as Button).grab_focus.call_deferred()


## The pre-match screen: the rules, then on to the stake picker or back out.
func _challenge(npc: NpcData) -> void:
	_npc = npc
	_stack_view.show_stack([])
	var pool := _stake_pool()
	var buttons: Dictionary[String, Callable] = {}
	if can_stake(pool.size(), npc.opponent, npc.house_rule):
		buttons["Pick your pogs"] = _open_stake_picker
	buttons[_leave_label()] = _leave
	var text := pre_match_text(npc, pool.size())
	if _rematch:
		text = "%s\n%s" % [_REMATCH_TEXT, text]
	if _tournament:
		text = "Fiesta tournament · %s\n%s\nYour staked pogs are not at risk." % [
				GameState.tournament.bracket.round_name(), text]
		if not _lent.is_empty():
			text += "\nThe kagawad lends you %s for this match." % MenuScreen.commons(_lent.size())
	_show_menu(text, buttons)


## What the player can put on the stack: the bag, plus any pogs lent for a tournament round.
func _stake_pool() -> Array[PogData]:
	return GameState.bag + _lent


func _leave_label() -> String:
	if _tournament:
		return "Back to the plaza"
	if not _story:
		return "Back to the opponents"
	var area := SceneFlow.area_data(SceneFlow.current_area)
	if SceneFlow.current_area == SceneFlow.STREET or area == null:
		return "Back to the street"
	return "Back to the %s" % area.display_name.to_lower()


## Shows the one-line hint for a flag the first time only (see Onboarding). Never blocks input.
func _show_hint(flag: StringName) -> void:
	if not Onboarding.hint_due(flag, GameState.flags):
		return
	GameState.set_flag(flag)
	if _hint == null:
		_hint = Label.new()
		_hint.theme = _hud.theme
		_hint.theme_type_variation = &"HudLabel"
		_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		# A line that wraps grows away from the meter, not onto it.
		_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_hint.offset_left = HINT_MARGIN
		_hint.offset_right = -HINT_MARGIN
		$UI.add_child(_hint)
	_hint.offset_bottom = -HINT_MARGIN - hint_lift(flag)
	_hint.offset_top = _hint.offset_bottom - HINT_HEIGHT
	_hint.text = Onboarding.HINTS[flag]
	_hint.show()


## The first press dismisses the hint and is still passed on.
func _input(event: InputEvent) -> void:
	if _hint != null and _hint.visible and event.is_pressed() and not event is InputEventMouseMotion:
		_hint.hide()


## Back (Esc / B) acts as the leave button, but only on a menu that has one. Pickers and the slam
## handle their own input, and the menu is hidden while they are up.
static func cancel_leaves(menu_visible: bool, menu_has_leave: bool) -> bool:
	return menu_visible and menu_has_leave


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and cancel_leaves(_menu.visible, _menu_has_leave):
		get_viewport().set_input_as_handled()
		_leave()


func _open_stake_picker() -> void:
	_show_hint(&"hint_stake")
	_menu.hide()
	_stake_picker.open(_stake_pool(), MatchRules.stake_size(_npc.house_rule, 1))


## Back from the stake picker to the pre-match screen; nothing has been staked yet.
func _on_stake_cancelled() -> void:
	Audio.play_sfx(Audio.SFX_UI_BACK)
	_challenge(_npc)


## Out of this match: to the street, or to the test menu.
func _leave() -> void:
	Audio.play_sfx(Audio.SFX_UI_BACK)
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
	_top_picker.hide()
	_staked = take_stake(GameState.bag, pogs)
	state = new_state(_npc, GameState.equipped_slammer, pogs.size())
	state.stack = rules.build_stack(pogs, GameState.opponent_stake(_npc, pogs.size(), rng), rng, state.house_rule)
	_last_slam = ""
	_end_note = ""
	_stack_view.show_stack(state.stack)
	_show_hint(&"hint_hand")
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
		_show_hint(&"hint_slam")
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
		_end_note = "Miss! %s gets the whole stack." % _npc.display_name if who == "You" else "Miss! You get the whole stack."
	_stack_view.play_outcome(outcome)
	await _stack_view.outcome_finished
	if not outcome.won.is_empty(): Audio.play_sfx(Audio.SFX_WIN_POG)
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
	if _tournament:
		_finish_tournament_match(mine, theirs)
		return
	var old_title := GameState.reputation_title()
	var line := GameState.apply_match_result(_npc, state)
	var text := result_text(_npc.display_name, mine, theirs, state.stake_per_side,
			line, old_title, GameState.reputation_title())
	if not _end_note.is_empty():
		text = _end_note + "\n" + text
	if _story:
		GameState.save_game()
		var back: Dictionary[String, Callable] = {_leave_label(): _leave}
		_show_menu(text, back)
	else:
		_show_opponent_menu(text + "\n\nPlay again:")


## A tournament round never calls apply_match_result: nothing changes hands.
func _finish_tournament_match(mine: int, theirs: int) -> void:
	var run := GameState.tournament
	SceneFlow.last_tournament = run
	var line := settle_tournament_match(_staked, mine, theirs)
	var text := tournament_result_text(_npc.display_name, mine, theirs, line, run)
	if not _end_note.is_empty():
		text = _end_note + "\n" + text
	GameState.save_game()
	var back: Dictionary[String, Callable] = {_leave_label(): _leave}
	_show_menu(text, back)


func _update_hud() -> void:
	_hud.show()
	var turn := "You" if state.turn == MatchEnums.Side.PLAYER else _npc.display_name
	_hud.text = "vs %s   ·   Slam %d   ·   Turn: %s\n%s\nYou won %d   ·   %s won %d   ·   Stack %d\n%s" % [
			_npc.display_name, state.slam_count + 1, turn, rules_text(_npc),
			state.player_won.size(), _npc.display_name, state.opponent_won.size(), state.stack.size(),
			_last_slam]
