class_name Onboarding
extends RefCounted
## Owner: feat/onboarding. What a new player is told: the real key names, and the first-time hint lines.

## Hint flag -> its one line. Each shows once per save.
const HINTS: Dictionary[StringName, String] = {
	&"hint_stake": "Pick the pogs you want to risk. The other kid has to agree to the stake.",
	&"hint_hand": "Rock, paper, scissors decides who slams first.",
	&"hint_slam": "Press once to lock your aim, then press again to stop the power bar in the green.",
}

## Actions listed on the How to play screen: label, then the actions it covers.
const CONTROLS: Array[Array] = [
	["Move", [&"move_left", &"move_right", &"move_up", &"move_down"]],
	["Talk or use", [&"interact"]],
	["Open the bag", [&"open_bag"]],
	["Zoom", [&"zoom_in", &"zoom_out"]],
	["Pause", [&"pause"]],
	["Accept", [&"ui_accept"]],
	["Back", [&"ui_cancel"]],
]

## Pad button index -> name shown (Xbox layout).
const PAD_BUTTONS: Dictionary[int, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_Y: "Y", JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad", JOY_BUTTON_DPAD_DOWN: "D-pad",
	JOY_BUTTON_DPAD_LEFT: "D-pad", JOY_BUTTON_DPAD_RIGHT: "D-pad",
}

## The idea of the game, one short line each.
const IDEA: Array[String] = [
	"Stake pogs, then slam them. The pogs that flip over are yours.",
	"Rock, paper, scissors decides who slams first.",
	"Slamming takes two presses: lock your aim, then stop the power bar in the green.",
	"Win pogs, trade with the kids and fill your album.",
]


## Whether the hint for flag should show now: it has not been shown on this save.
static func hint_due(flag: StringName, flags: Dictionary) -> bool:
	return HINTS.has(flag) and not flags.get(flag, false)


## The keys and buttons bound to actions, e.g. "A, Left, D, Right / Left stick". Keyboard and mouse
## first, then the pad. Each name appears once.
static func bindings_text(actions: Array) -> String:
	var keys: Array[String] = []
	var pad: Array[String] = []
	for action: StringName in actions:
		for event: InputEvent in InputMap.action_get_events(action):
			var target := pad if event is InputEventJoypadButton or event is InputEventJoypadMotion else keys
			var text := _event_name(event)
			if not text.is_empty() and not target.has(text):
				target.append(text)
	var parts: Array[String] = []
	for group: Array[String] in [keys, pad]:
		if not group.is_empty():
			parts.append(", ".join(group))
	return " / ".join(parts)


static func _event_name(event: InputEvent) -> String:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.keycode == KEY_KP_ENTER:
			return ""
		return OS.get_keycode_string(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
	if event is InputEventMouseButton:
		return "Wheel up" if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP else "Wheel down"
	if event is InputEventJoypadMotion:
		return "Left stick" if (event as InputEventJoypadMotion).axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y] else "Stick"
	if event is InputEventJoypadButton:
		return PAD_BUTTONS.get((event as InputEventJoypadButton).button_index, "Button")
	return ""
